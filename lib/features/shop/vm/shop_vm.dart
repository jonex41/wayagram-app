import 'package:flutter/widgets.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/features/shop/data/model/shop_state.dart';
import 'package:wayagram/features/shop/data/repo/shop_repository.dart';
import 'package:wayagram/features/shop/seller/data/model/category_response_model.dart';
import 'package:wayagram/features/shop/seller/data/model/product_response_model.dart';
import 'package:wayagram/features/shop/seller/data/model/review_repsonse_model.dart';
import 'package:wayagram/features/shop/seller/data/model/seller_metrics_response_model.dart';
import 'package:wayagram/features/shop/seller/data/model/shop_banner_response.dart';
import 'package:wayagram/features/shop/seller/data/model/shop_setting_response.dart';

part 'shop_vm.g.dart';

@riverpod
class ShopVm extends _$ShopVm {
  @override
  ShopState build() {
    return ShopState();
  }

  Future<SelectTypePaginatedResult?> allCategories(int page) async {
    try {
      final response = await ShopRepository.instance.getAllCategories(page);

      List<Select> selectCategories = [];

      if (response.success) {
        CategoryResponseModel responseModel =
            CategoryResponseModel.fromJson(response.data);

        final List<CategoryData?> categories =
            responseModel.data?.categories ?? [];
        selectCategories = categories.map((val) {
          return Select(
            label: val?.name ?? '',
            value: val?.id ?? '',
            image: val?.image ?? '',
          );
        }).toList();

        state = state.copyWith(
            totalNoOfCategoryPages:
                responseModel.data?.pagination?.totalPages ?? 0);

        state = state.copyWith(categories: selectCategories);
      }
      return SelectTypePaginatedResult(
          items: selectCategories, totalPages: state.totalNoOfCategoryPages);
    } catch (_) {
      return null;
    }
  }

  void setCategory(List<String>? categoryIds) {
    state = state.copyWith(selectedCategoryId: categoryIds);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<bool?> reviewProduct(
      {required String raterId,
      String? productId,
      String? shopId,
      required int score,
      required String review,
      required BuildContext context}) async {
    try {
      state = state.copyWith(isReviewing: true);
      final response = await ShopRepository.instance.createRating(
          raterId: raterId,
          score: score,
          productId: productId,
          review: review,
          type: "Shop");

      bool isSuccess = false;
      if (response.success) {
        isSuccess = true;
      } else {
        isSuccess = false;
      }

      return isSuccess;
    } catch (_) {
      return null;
    } finally {
      state = state.copyWith(isReviewing: false);
    }
  }

  Future<void> getProductReviews({required String productId}) async {
    try {
      final response =
          await ShopRepository.instance.getProductRating(productId: productId);

      if (response.success) {
        ReviewRepsonseModel responseModel =
            ReviewRepsonseModel.fromJson(response.data);
        state = state.copyWith(reviews: responseModel.data);
      }
    } catch (_) {}
  }

  Future<void> topSelling() async {
    try {
      state = state.copyWith(isLoading: true);

      final response = await ShopRepository.instance.getTopSellingProducts();

      if (response.success) {
        final data = response.data['data'] as List;

        state = state.copyWith(
            topSelling: data.map((c) => Product.fromJson(c)).toList());
      }
      state = state.copyWith(isLoading: false);
    } catch (_) {}
  }

  Future<PaginatedResult<Product>?> getAllProducts(
      {required int page, int limit = 20}) async {
    state = state.copyWith(isLoading: true);
    try {
      final response =
          await ShopRepository.instance.getProducts(page: page, limit: limit);
      List<Product> allProducts = [];
      bool hasNextPage = false;
      if (response.success) {
        ProductResponse productResponse =
            ProductResponse.fromJson(response.data);
        allProducts = productResponse.data.data;
        hasNextPage = productResponse.data.pagination.hasNextPage ?? false;
        state = state.copyWith(products: allProducts);
      }
      return PaginatedResult(hasNextPage: hasNextPage, items: allProducts);
    } catch (_) {
      return null;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<PaginatedResult<Product>?> getAllWayaDealProducts(
      {required int page, int limit = 20}) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await ShopRepository.instance
          .getOngoingWayaDealProducts(page: page, limit: limit);
      List<Product> allProducts = [];
      bool hasNextPage = false;
      if (response.success) {
        ProductResponse productResponse =
            ProductResponse.fromJson(response.data);
        allProducts = productResponse.data.data;
        hasNextPage = productResponse.data.pagination.hasNextPage ?? false;
        state = state.copyWith(wayaDealProducts: allProducts);
      }
      return PaginatedResult(hasNextPage: hasNextPage, items: allProducts);
    } catch (_) {
      return null;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<List<BannerDoc>?> getShopBanner() async {
    try {
      final response = await ShopRepository.instance.getBanner();

      List<BannerDoc> banners = [];
      if (response.success) {
        BannerResponse bannerResponse = BannerResponse.fromJson(response.data);
        banners = bannerResponse.data.docs;

        return banners;
      } else {
        return null;
      }
    } catch (_) {
      return null;
    }
  }

  Future<void> getShopMetrics({required String shopId}) async {
    try {
      final response =
          await ShopRepository.instance.getShopMetrics(shopId: shopId);

      if (response.success) {
        ShopMetricsResponse shopMetricResponse =
            ShopMetricsResponse.fromJson(response.data);
        state = state.copyWith(sellerMetrics: shopMetricResponse.data);
      }
    } catch (_) {}
  }

  List<Product> get filteredProducts {
    if (state.products.isEmpty) return [];
    return state.products.where((product) {
      // category filter
      if (state.selectedCategoryId != null &&
          state.selectedCategoryId!.isNotEmpty &&
          !state.selectedCategoryId!.contains(product.categoryId)) {
        return false;
      }

      // search filter
      if (state.searchQuery.isNotEmpty) {
        final query = state.searchQuery.toLowerCase();
        return product.name.toLowerCase().contains(query) ||
            product.description.toLowerCase().contains(query);
      }

      return product.wayagramDeal == null;
    }).toList();
  }

  Future<bool?> updateShopSettings(
      {bool notifyFriendsAboutProductPosts = false,
      bool makeProductPostsPublic = false}) async {
    try {
      //  state = state.copyWith(isReviewing: true);
      final response = await ShopRepository.instance.updateShopSettings(
          notifyFriendsAboutProductPosts, makeProductPostsPublic);

      bool isSuccess = false;
      if (response.success) {
        isSuccess = true;
      } else {
        isSuccess = false;
      }

      return isSuccess;
    } catch (_) {
      return null;
    } finally {
      // state = state.copyWith(isReviewing: false);
    }
  }

  Future<bool?> updateQuotationSettings({
    bool? receiveQuotationRequests,
    bool? makeRequestsPublic,
    bool? displayQuotationRequestsInFeed,
  }) async {
    try {
      //  state = state.copyWith(isReviewing: true);
      final response = await ShopRepository.instance.updateQuotationSettings(
          receiveQuotationRequests!,
          makeRequestsPublic!,
          displayQuotationRequestsInFeed!);

      bool isSuccess = false;
      if (response.success) {
        isSuccess = true;
      } else {
        isSuccess = false;
      }

      return isSuccess;
    } catch (_) {
      return null;
    } finally {
      // state = state.copyWith(isReviewing: false);
    }
  }

  Future<ShopSettingsModel?> getShopSettings() async {
    try {
      final response = await ShopRepository.instance.getShopSettings();

      if (response.success) {
        ShopSettingsModel shopMetricResponse =
            ShopSettingsModel.fromJson(response.data);
        return shopMetricResponse;
      }
    } catch (_) {}
    return null;
  }
    Future<bool> updateShopViewCount(String shopId) async {
    final response = await ShopRepository.instance.updateShopViewCount(shopId: shopId);
    return response.success;
  }
}
