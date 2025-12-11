import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/features/shop/data/repo/shop_repository.dart';
import 'package:wayagram/features/shop/seller/data/model/seller_product_response_model.dart';
import 'package:wayagram/features/shop/seller/data/model/seller_products_state.dart';

part 'seller_products_vm.g.dart';

@riverpod
class SellerProductsVm extends _$SellerProductsVm {
  @override
  SellerProductState build() {
    return SellerProductState();
  }

  Future<void> sellerProducts({required String shopId}) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await ShopRepository.instance
          .getSellerProducts(shopId: shopId, page: state.page);
      List<SellerProduct> sellerProducts = [];

      if (response.success) {
        SellerProductResponseModel responseModel =
            SellerProductResponseModel.fromJson(response.data);
        sellerProducts = responseModel.data.products;
        state = state.copyWith(products: sellerProducts);
        filteredProducts(searchText: '');
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void setCategory(List<String>? categoryIds) {
    state = state.copyWith(selectedCategoryId: categoryIds);
  }

  Future<void> filteredProducts({required String searchText}) async {
    if (state.products.isEmpty) {
      state = state.copyWith(filteredProducts: []);
    }

    final filteredProducts = state.products.where((product) {
      // category filter
      if (state.selectedCategoryId.isNotEmpty &&
          !state.selectedCategoryId.contains(product.categoryId)) {
        return false;
      }

      // search filter
      if (searchText.isNotEmpty) {
        final query = searchText.toLowerCase();
        if (!product.name.toLowerCase().contains(query) &&
            !product.description.toLowerCase().contains(query)) {
          return false;
        }
      }

      return product.wayagramDeal == null;
    }).toList();

    state = state.copyWith(filteredProducts: filteredProducts);
  }
}
