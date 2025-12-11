import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/components/waya_snackbar.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/shop/data/repo/shop_repository.dart';
import 'package:wayagram/features/shop/seller/data/model/favorites_response_model.dart';
import 'package:wayagram/features/shop/seller/data/model/product_response_model.dart';

part 'product_detail_vm.g.dart';

class ProductDetailState {
  final Product? product;
  final bool isProductOwner;
  final List<Product>? similarProduct;
  final bool isLoading;

  ProductDetailState({
    this.product,
    this.isProductOwner = false,
    this.isLoading = false,
    this.similarProduct = const [],
  });

  ProductDetailState copyWith({
    Product? product,
    bool? isProductOwner,
    bool? isLoading,
    List<Product>? similarProduct,
  }) {
    return ProductDetailState(
      product: product ?? this.product,
      similarProduct: similarProduct ?? this.similarProduct,
      isLoading: isLoading ?? this.isLoading,
      isProductOwner: isProductOwner ?? this.isProductOwner,
    );
  }
}

@riverpod
class ProductDetailVm extends _$ProductDetailVm {
  @override
  ProductDetailState build() {
    return ProductDetailState();
  }

  Future<Product?> getCurrentProduct({required String id}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await ShopRepository.instance.getProductById(id: id);
      Product? singleProduct;
      if (response.success) {
        final ProductResponse data = ProductResponse.fromJson(response.data);
        final Product product = data.data.data[0];
        state = state.copyWith(product: product);
        singleProduct = product;
        state = state.copyWith(
            isProductOwner: product.vendorId == ConversationState.self.id);
      }

      return singleProduct;
    } catch (_) {
      return null;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> likeProduct() async {
    try {
      final response = await ShopRepository.instance.addToFavorite(
          productId: state.product!.id, userId: ConversationState.self.id);
      if (response.success) {
        WayaSnackBar.showToast("Added to your favorites");
      }
    } catch (_) {}
  }

  Future<void> unlikeProduct() async {
    try {
      final response = await ShopRepository.instance
          .removeFromFavorite(favoriteId: state.product!.id);
      if (response.success) {
        WayaSnackBar.showToast("Removed from your favorites");
      }
    } catch (_) {}
  }

  Future<List<FavoriteItem>?> getFavorites() async {
    try {
      state = state.copyWith(isLoading: true);

      final response = await ShopRepository.instance.fetchFavorites();
      List<FavoriteItem> favorites = [];
      if (response.success) {
        FavoritesResponse favoritesResponse =
            FavoritesResponse.fromJson(response.data);

        if (favoritesResponse.data.favorites.isNotEmpty) {
          favorites = favoritesResponse.data.favorites;
        }
      }
      state = state.copyWith(isLoading: false);

      return favorites;
    } catch (_) {
      return null;
    }
  }
}
