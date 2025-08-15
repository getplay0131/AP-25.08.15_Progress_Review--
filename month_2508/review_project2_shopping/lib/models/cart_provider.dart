import 'package:flutter/material.dart';
import 'package:review_project2_shopping/models/cartItem.dart';
import 'dart:convert';
import 'package:review_project2_shopping/utils/shared_prefs_util.dart';

// 상태 객체 : ChangeNotifier를 상속 >> 상태를 공유하는 전역 상태 객체로 만들어짐
class CartProvider extends ChangeNotifier {
  CartProvider({required this.object}) {
    reloadCart(); // 생성자에서 SharedPreferences 로딩
  }

  final dynamic object;

  List<CartItem> _cartItems = []; // 장바구니 아이템 목록
  bool _isLoading = true; // SharedPreferences 로딩 상태

  // REFACTOR: 특정 상품을 찾는 공용 메서드 추가 (UI/다른 메서드 중복 제거)
  CartItem? findItem(String productId) {
    try {
      return _cartItems.firstWhere((e) => e.productId == productId);
    } catch (_) {
      return null;
    }
  }

  // 장바구니의 상품 추가 (이미 존재하면 증가)
  void addItem(CartItem item) {
    final existing = findItem(item.productId);
    if (existing != null) {
      // 있다면 수량 증가
      existing.increment(); // REUSE: CartItem.increment 활용
    } else {
      _cartItems.add(item); // 없다면 새로 추가
    }
    _saveAndNotify();
  }

  // REFACTOR: 장바구니 수량 +1 편의 메서드 (UI에서 수량 계산 로직 제거)
  void incrementQuantity(String productId) {
    final item = findItem(productId);
    if (item == null) return;
    item.increment(); // REUSE
    _saveAndNotify();
  }

  // REFACTOR: 장바구니 수량 -1 편의 메서드 (0이 되면 제거)
  void decrementQuantity(String productId) {
    final item = findItem(productId);
    if (item == null) return;
    if (item.quantity > 1) {
      item.decrement(); // REUSE
      _saveAndNotify();
    } else {
      // 수량 1에서 감소 시 제거
      removeItem(productId);
    }
  }

  // 장바구니 상품 제거
  void removeItem(String productId) {
    _cartItems.removeWhere((cartItem) => cartItem.productId == productId);
    _saveAndNotify();
  }

  // 장바구니 수량 변경 (직접 설정) - 내부적으로 findItem 재사용
  void updateItemQuantity(String productId, int quantity) {
    final item = findItem(productId);
    if (item == null) return;
    if (quantity > 0) {
      item.quantity = quantity; // 직접 설정이 필요한 경우
      _saveAndNotify();
    } else {
      removeItem(productId);
    }
  }

  // 장바구니 아이템 목록 반환
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);

  // 장바구니 총 금액 계산
  int get totalAmount =>
      _cartItems.fold(0, (total, item) => total + item.totalPrice);

  // 장바구니 총 아이템 개수 반환
  int get itemCount => _cartItems.length;

  // 상품 아이디 통한 장바구니 내에 아이템 조회
  bool containsItem(String productId) =>
      _cartItems.any((cartItem) => cartItem.productId == productId);

  // REFACTOR: 의미를 명확히 한 별칭 메서드 (UI 가독성 향상)
  bool isInCart(String productId) => containsItem(productId);

  // SharedPreferences 로딩 상태 반환
  bool get isLoading => _isLoading;

  // 내부 저장 + notify 묶음 (중복 제거)
  Future<void> _saveAndNotify() async {
    await _saveCart();
    notifyListeners();
  }

  // SharedPreferences 저장
  Future<void> _saveCart() async {
    final cartJson = jsonEncode(
      _cartItems.map((e) => e.toJson()).toList(), // 장바구니 아이템을 JSON으로 변환
    );
    await SharedPrefsUtil.saveString('cart_items', cartJson);
  }

  // SharedPreferences 불러오기 + 로딩 상태 관리
  Future<void> _loadCart() async {
    _isLoading = true;
    notifyListeners();
    final cartJson = await SharedPrefsUtil.loadString(
      'cart_items',
    ); // 장바구니 아이템 JSON 문자열 불러오기
    final decoded = SharedPrefsUtil.decodeJson(cartJson); // 제이슨 디코딩
    if (decoded is List) {
      try {
        _cartItems = decoded.map((e) => CartItem.fromJson(e)).toList();
      } catch (e) {
        _cartItems = [];
      }
    } else {
      _cartItems = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  // 외부에서 강제로 다시 불러올 수 있도록 public 메서드
  Future<void> reloadCart() async => _loadCart();
}
