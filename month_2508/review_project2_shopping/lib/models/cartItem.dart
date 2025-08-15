import 'package:review_project2_shopping/models/product.dart';

class CartItem {
  // 장바구니 아이템 모델
  final String productId;
  final String productName;
  final int price;
  int quantity;
  final String? imageUrl;
  final String? description;
  final category categoryType;

  CartItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.categoryType,
    this.imageUrl,
    this.description,
  });

  // REFACTOR: product -> CartItem 변환 편의 factory (UI에서 중복 필드 매핑 제거)
  factory CartItem.fromProduct(product p, {int quantity = 1}) => CartItem(
    productId: p.getProductId,
    productName: p.getProductName,
    price: p.getPrice,
    quantity: quantity,
    categoryType: p.getCategoryType,
    imageUrl: p.getImageUrl,
    description: p.getDescription,
  );

  // 총 금액 계산
  int get totalPrice => price * quantity;

  // 수량 증가
  void increment() {
    quantity += 1;
  }

  // 수량 감소 (최소 1)
  void decrement() {
    if (quantity > 1) {
      quantity -= 1;
    }
  }

  // --- JSON 변환 메서드 ---
  // 데이터를 제이슨 형식 즉 맵 구조로 변환한다.
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'price': price,
    'quantity': quantity,
    'imageUrl': imageUrl,
    'description': description,
    'categoryType': categoryType.index,
  };

  // 제이슨에서 데이터 추출하는 팩토리 생성자
  // 제이슨을 받아서 카트아이템에 데이터를 받아서 반환
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    productId: json['productId'],
    productName: json['productName'],
    price: json['price'],
    quantity: json['quantity'],
    imageUrl: json['imageUrl'],
    description: json['description'],
    categoryType: category.values[json['categoryType']],
  );
}
