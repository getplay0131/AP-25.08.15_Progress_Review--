// 25-08-15
// 자기화 표시한곳 까지 진행
// TODO : 주석으로 기능과 로직 정리 후 그날 투두 진행하기.
import 'package:flutter/material.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';
import 'package:review_project2_shopping/models/product.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/cartItem.dart';
import 'package:review_project2_shopping/screens/product_content_screen.dart';
import 'package:review_project2_shopping/models/favorite_provider.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({Key? key}) : super(key: key);

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  // 이넘 클래스를 활용해 카테고리를 정의
  final Map<category, String> categoryKor = {
    category.ELECTRONICS: '전자제품',
    category.CLOTHING: '의류',
    category.HOME: '홈',
    category.BEAUTY: '뷰티',
    category.SPORTS: '스포츠',
    category.TOYS: '장난감',
  };

  List<product> productList = [];
  List<product> filteredList = [];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // 폼 키
  final TextEditingController _searchController =
      TextEditingController(); // 검색 컨트롤러
  String _errorMessage = '';
  category? selectedCategory; // 선택된 카테고리
  bool showFavoritesOnly = false; // 좋아요 필터링 여부

  // 임시 상품 > 상품 ID가 없거나 잘못된 경우를 대비
  product tempProduct = product(
    productId: '000',
    productName: '임시 상품',
    price: 0,
    stock: 0,
    description: '임시 상품 설명',
    categoryType: category.ELECTRONICS,
  );

  // 상품 목록을 동적으로 초기화
  final List<product> initialProducts = [
    product(
      productId: '001',
      productName: '상품1',
      price: 10000,
      stock: 50,
      description: '상품1 설명',
      categoryType: category.CLOTHING,
    ),
    product(
      productId: '002',
      productName: '상품2',
      price: 20000,
      stock: 30,
      description: '상품2 설명',
      categoryType: category.ELECTRONICS,
    ),
    product(
      productId: '003',
      productName: '상품3',
      price: 30000,
      stock: 20,
      description: '상품3 설명',
      categoryType: category.BEAUTY,
    ),
  ];

  @override
  void initState() {
    super.initState();
    productList.addAll(initialProducts); // 초기 상품 목록 추가
    filteredList = List.from(productList);
  }

  // 입력값 검증 메서드
  bool validateSearch(String keyword) {
    return keyword.trim().length >= 2;
  }

  // 입력값 검색 메서드
  void performSearch() {
    String keyword = _searchController.text.trim(); // 검색어

    // 선택된 카테고리가 null인 경우 전체 상품 목록을 기준으로 필터링
    List<product> baseList = selectedCategory == null
        ? productList
        : productList.where((p) => p.categoryType == selectedCategory).toList();

    if (validateSearch(keyword)) {
      // 이 화면에서만 상태관리
      setState(() {
        _errorMessage = '';
        filteredList = baseList.where((p) {
          // REFACTOR: getter 활용으로 null 방어 중복 제거
          final name = p.getProductName.toLowerCase();
          final desc = p.getDescription.toLowerCase();
          final priceStr = p.getPrice.toString();
          final categoryEng = p.getCategoryType.name.toLowerCase();
          final categoryKorStr = categoryKor[p.categoryType] ?? '';
          final keywordLower = keyword.toLowerCase();

          // 검색어가 상품명, 설명, 가격, 카테고리(영어, 한국어)에 포함되는지 확인
          return name.contains(keywordLower) ||
              desc.contains(keywordLower) ||
              priceStr.contains(keywordLower) ||
              categoryEng.contains(keywordLower) ||
              categoryKorStr.contains(keyword);
        }).toList();
        if (filteredList.isEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('검색 결과가 없습니다.')));
        }
      });
    } else {
      setState(() {
        _errorMessage = '검색어를 2글자 이상 입력해주세요.';
        filteredList = baseList;
      });
    }
  }

  Widget buildCategoryChips() {
    return Wrap(
      spacing: 8,
      children: [
        ...category.values.map((cat) {
          return ChoiceChip(
            label: Text(categoryKor[cat]!),
            selected: selectedCategory == cat,
            onSelected: (selected) {
              setState(() {
                selectedCategory = selected ? cat : null;
                if (_searchController.text.trim().isNotEmpty &&
                    validateSearch(_searchController.text.trim())) {
                  performSearch();
                } else {
                  filteredList = selectedCategory == null
                      ? List.from(productList)
                      : productList
                            .where((p) => p.categoryType == selectedCategory)
                            .toList();
                }
              });
            },
          );
        }),
        Consumer<FavoriteProvider>(
          builder: (context, favoriteProvider, child) {
            return ChoiceChip(
              label: const Text('❤️ 좋아요'),
              selected: showFavoritesOnly,
              onSelected: (selected) {
                setState(() {
                  showFavoritesOnly = selected; // 좋아요 필터링 상태 변경
                  filterByFavorites(favoriteProvider);
                });
              },
            );
          },
        ),
      ],
    );
  }

  // 여기부터 이해 및 주석으로 정리 필요 [ 작성일 : 25-08-15]
  void filterByFavorites(FavoriteProvider favoriteProvider) {
    if (showFavoritesOnly) {
      filteredList = productList
          .where(
            (p) => favoriteProvider.isFavorite(p.getProductId),
          ) // REFACTOR: getter 사용
          .toList();
    } else {
      filteredList = selectedCategory == null
          ? List.from(productList)
          : productList
                .where((p) => p.categoryType == selectedCategory)
                .toList();
    }
    setState(() {});
  }

  Widget buildSearchForm() {
    return Form(
      key: _formKey,
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: '상품 검색 (이름, 설명, 가격, 카테고리)',
                border: OutlineInputBorder(),
              ),
              onFieldSubmitted: (_) => performSearch(),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: performSearch,
              child: const Text('검색'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('상품 목록'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Badge(
                  label: Text("${cart.itemCount}"),
                  child: IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.pushNamed(context, '/cart');
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Consumer<FavoriteProvider>(
        builder: (context, favoriteProvider, child) {
          final displayList = showFavoritesOnly
              ? filteredList
                    .where(
                      (p) => favoriteProvider.isFavorite(
                        p.getProductId,
                      ), // REFACTOR: getter 사용
                    )
                    .toList()
              : filteredList;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildSearchForm(),
                    const SizedBox(height: 12),
                    buildCategoryChips(),
                    if (_errorMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _errorMessage,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: displayList.isEmpty
                    ? Center(
                        child: Text(
                          '검색 결과가 없습니다.',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              childAspectRatio: 0.8,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: displayList.length,
                        itemBuilder: (context, index) {
                          final item = displayList[index].productId == null
                              ? tempProduct
                              : displayList[index];
                          final isFav = favoriteProvider.isFavorite(
                            item.getProductId, // REFACTOR: getter 사용
                          );
                          return Card(
                            margin: const EdgeInsets.all(4),
                            elevation: 2,
                            child: InkWell(
                              onTap: () => navigateToProductContentScreen(item),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item.getProductName, // getter
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            isFav
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            color: isFav
                                                ? Colors.red
                                                : Colors.grey,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            favoriteProvider.toggleFavorite(
                                              item.getProductId, // getter
                                            );
                                            if (showFavoritesOnly) {
                                              filterByFavorites(
                                                favoriteProvider,
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.getDescription, // getter
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 12),
                                    Expanded(
                                      child: Container(
                                        width: double.infinity,
                                        height: double.infinity,
                                        color: Colors.grey[300],
                                        alignment: Alignment.center,
                                        child: const Text(
                                          '사진 추가 예정',
                                          style: TextStyle(
                                            color: Colors.black54,
                                            fontSize: 12,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '₩${item.getPrice}', // getter
                                      style: const TextStyle(
                                        color: Colors.green,
                                      ),
                                    ),
                                    Text(
                                      '재고: ${item.getStock}', // getter
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      '카테고리: ${categoryKor[item.categoryType] ?? ''}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        cacheExtent: 1000,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void navigateToProductContentScreen(product selectedProduct) {
    Navigator.pushNamed(
      context,
      '/productContent',
      arguments: {'product': selectedProduct},
    );
  }
}
