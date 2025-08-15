// lib/models/favorite_provider.dart
import 'package:flutter/material.dart';
import 'package:review_project2_shopping/utils/shared_prefs_util.dart';

// 좋아요 제공자 클래스
// ChangeNotifier를 상속받아 상태 관리
// SharedPreferences를 사용하여 좋아요 상태를 저장하고 불러옴
class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favoriteProductIds = {}; // 좋아요한 상품 ID를 저장하는 Set > 중복 방지

  FavoriteProvider() {
    _loadFavorites(); // 생성자에서 SharedPreferences에서 좋아요 목록을 불러옴
  }

  Set<String> get favoriteProductIds =>
      _favoriteProductIds; // 좋아요한 상품 ID 목록을 반환

  bool isFavorite(String productId) => _favoriteProductIds.contains(productId);

  // 좋아요 전환
  void toggleFavorite(String productId) {
    if (_favoriteProductIds.contains(productId)) {
      _favoriteProductIds.remove(productId);
    } else {
      _favoriteProductIds.add(productId);
    }
    _saveFavorites(); // SharedPreferences에 좋아요 목록 저장
    notifyListeners(); // 상태 변경 알림
  }

  // 전체 좋아요 상품 ID 목록 반환
  Future<void> _saveFavorites() async {
    await SharedPrefsUtil.saveStringList(
      'favorite_products',
      _favoriteProductIds.toList(),
    );
  }

  Future<void> _loadFavorites() async {
    final list = await SharedPrefsUtil.loadStringList('favorite_products');
    _favoriteProductIds.clear(); // 기존 목록 초기화
    _favoriteProductIds.addAll(list);
    notifyListeners();
  }
}
