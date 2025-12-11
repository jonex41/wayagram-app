import 'package:wayagram/features/shop/seller/data/model/seller_product_response_model.dart';

class SellerProductState {
  final bool isLoading;
  final List<SellerProduct> products;
  final int page;
  final List<String> selectedCategoryId;
  final List<SellerProduct> filteredProducts;

  SellerProductState({
    this.isLoading = false,
    this.products = const [],
    this.selectedCategoryId = const [],
    this.filteredProducts = const [],
    this.page = 1,
  });

  SellerProductState copyWith({
    bool? isLoading,
    List<SellerProduct>? products,
    List<String>? selectedCategoryId,
    List<SellerProduct>? filteredProducts,
    int? page,
  }) {
    return SellerProductState(
      isLoading: isLoading ?? this.isLoading,
      products: products ?? this.products,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      page: page ?? this.page,
    );
  }
}
