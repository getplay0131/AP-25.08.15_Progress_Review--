// review_project2_shopping/lib/screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';
import 'package:review_project2_shopping/models/cartItem.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(
      context,
    ); // CartProvider 상태 접근 > 프로바이더 접근 코드 이해하고 자주 써보기
    final cartItems = cartProvider.cartItems; // 장바구니 아이템 목록

    return Scaffold(
      appBar: AppBar(
        title: const Text('장바구니'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body:
          cartItems
              .isEmpty // 장바구니가 비어있을 때
          ? const Center(child: Text('장바구니가 비어 있습니다.'))
          : ListView.builder(
              // 장바구니 아이템 목록을 ListView로 표시
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final CartItem item =
                    cartItems[index]; // 각 아이템을 CartItem 타입으로 가져옴
                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 16,
                  ),
                  child: ListTile(
                    title: Text(item.productName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('가격: ₩${item.price}'),
                        Text('수량: ${item.quantity}'),
                        Text('총액: ₩${item.totalPrice}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // REFACTOR: setState 제거 -> provider 메서드 notifyListeners 사용
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () =>
                              // 클릭시 상태 변경 알림 > 인자로 해당 상품의 아이디 사용
                              cartProvider.decrementQuantity(item.productId),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () =>
                              cartProvider.incrementQuantity(item.productId),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () =>
                              cartProvider.removeItem(item.productId),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: Container(
        // 컨테이너의 하단에 장바구니 요약 정보 표시
        padding: const EdgeInsets.all(16),
        color: Colors.grey[200],
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '총 금액: ₩${cartProvider.totalAmount}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '총 상품: ${cartProvider.itemCount}개',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
