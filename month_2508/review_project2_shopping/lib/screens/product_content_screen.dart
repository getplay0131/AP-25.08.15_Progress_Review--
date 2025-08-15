import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/product.dart';
import 'package:review_project2_shopping/models/cartItem.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';

class ProductContentScreen extends StatelessWidget {
  const ProductContentScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments
            as Map?; //아규먼트를 가져오며 맵 타입으로 변환
    final product? item = args?['product'] as product?;

    if (item == null) {
      return const Scaffold(body: Center(child: Text('상품 정보가 없습니다.')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('상품 상세'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Consumer<CartProvider>(
              // CartProvider를 사용하여 장바구니 아이콘에 배지 표시 > 컨슈머로 장바구니 상태를 구독
              // CartProvider의 상태가 변경될 때마다 이 빌더가 호출되어 UI를 업데이트
              builder: (context, cart, child) {
                return Badge(
                  label: Text("${cart.itemCount}"),
                  child: IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.pushNamed(context, '/cart'); // 장바구니 화면으로 이동
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    // 상품 정보 영역
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item.getProductName, // REFACTOR: getter 재사용
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(item.getDescription), // getter
                            const SizedBox(height: 12),
                            Text('가격: ₩${item.getPrice}'),
                            Text('재고: ${item.getStock}'),
                            Text('카테고리: ${item.getCategoryType.name}'),
                          ],
                        ),
                      ),
                    ),
                    // 장바구니 추가 버튼
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Consumer<CartProvider>(
                        // 장바구니 상태를 구독
                        builder: (context, cartProvider, _) {
                          final inCart = cartProvider.isInCart(
                            item.getProductId,
                          ); // REFACTOR: 별칭 메서드 사용
                          return ElevatedButton(
                            onPressed: () {
                              if (!inCart) {
                                // 이미 있으면 재추가 방지
                                // REFACTOR: CartItem.fromProduct 사용
                                final cartItem = CartItem.fromProduct(
                                  item,
                                  quantity: 1,
                                );
                                cartProvider.addItem(cartItem); // 장바구니에 추가
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('장바구니에 추가되었습니다.'),
                                  ),
                                );
                              }
                            },
                            // 해당 상품이 장바구니에 존재 유무시 버튼 색의 차이 설정
                            child: Text(inCart ? '장바구니에 있음' : '장바구니에 추가'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: inCart
                                  ? Colors.grey
                                  : Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
