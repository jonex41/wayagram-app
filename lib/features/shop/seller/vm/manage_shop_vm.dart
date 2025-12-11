import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/features/auth/account_creation/data/model/business_account_model.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/general_settings/profile/data/repo/profile_repo.dart';
import 'package:wayagram/features/onboarding/vm/splash_screen_vm.dart';
import 'package:wayagram/features/shop/data/model/shop_state.dart';
import 'package:wayagram/features/shop/order/data/model/order_response_model.dart';
import 'package:wayagram/features/shop/order/data/repo/order_repository.dart';
import 'package:wayagram/features/shop/seller/data/model/delivery_request_response_model.dart';
import 'package:wayagram/features/shop/seller/data/model/manage_shop_state.dart';
import 'package:wayagram/features/shop/seller/data/model/seller_product_response_model.dart';
import 'package:wayagram/features/shop/seller/data/model/shared_shop_response_model.dart';
import 'package:wayagram/features/shop/seller/data/model/shop_response_model.dart';
import 'package:wayagram/features/shop/data/repo/shop_repository.dart';
import 'package:wayagram/features/shop/seller/views/create_shop/vm/create_shop_vm.dart';
import 'package:wayagram/features/shop/seller/vm/delivery_request_vm.dart';
import 'package:wayagram/features/shop/vm/shop_vm.dart';
import 'package:wayagram/shared/features/shop/model/default.dart';

part 'manage_shop_vm.g.dart';

List<SalesMetric> salesMetrics = [
  SalesMetric(title: "Total Sales", metrics: "0", color: Color(0xffE3EFFC)),
  SalesMetric(title: "Total Products", metrics: "0", color: Color(0xffE7F6EC)),
  SalesMetric(title: "Pending Orders", metrics: "0", color: Color(0xffFEF6E7)),
];

@riverpod
class ManageShopVm extends _$ManageShopVm {
  @override
  ManageShopState build() {
    return ManageShopState.initial();
  }

  Future<void> getSellerShops() async {
    try {
      state = state.copyWith(isLoading: true);

      await ref.read(splashScreenProvider.notifier).getNewToken();

      final profileRepo = ref.read(profileRepositoryProvider);
      final businessProfile = await profileRepo.getBusinessDataRepo(
        userId: ConversationState.self.id,
      );

      final shopMemberShops = await getManagedShops();
      BusinessAccountData? businessData;
      if (businessProfile.success) {
        businessData = BusinessAccountData.fromJson(
          businessProfile.data['data'],
        );

        state = state.copyWith(isPersonalNotUpgradedToBusiness: false);
      } else {
        if (shopMemberShops != null && shopMemberShops.isNotEmpty) {
          state = state.copyWith(isPersonalNotUpgradedToBusiness: false);
        } else {
          state = state.copyWith(isPersonalNotUpgradedToBusiness: true);
          state = state.copyWith(isLoading: false);
          return;
        }
      }

      final response = await ShopRepository.instance.getShopBySellerId(
        ConversationState.self.id,
      );

      if (response.success) {
        ShopResponseModel responseModel = ShopResponseModel.fromJson(
          response.data,
        );

        state = state.copyWith(hasShop: responseModel.data.shops.isNotEmpty);
        if (responseModel.data.shops.isEmpty) {
          await ref
              .read(createShopVmProvider.notifier)
              .createSellerShop(business: businessData);
          return;
        } else {
          state = state.copyWith(shop: responseModel.data.shops);
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<List<SharedShop>?> getManagedShops() async {
    try {
      final response = await ShopRepository.instance.getManageShopById(
        ConversationState.self.id,
      );

      List<SharedShop> sharedShop = [];
      if (response.success) {
        SharedShopResponse sharedShopResponse = SharedShopResponse.fromJson(
          response.data,
        );
        sharedShop = sharedShopResponse.data;
        state = state.copyWith(sharedShop: sharedShopResponse.data);
      }

      return sharedShop;
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshShops() async {
    await getSellerShops();
  }

  Future<void> getCurrentShop(String? shop) async {
    try {
      state = state.copyWith(isLoadingOrder: true);
      final result = await ref
          .read(manageShopVmProvider.notifier)
          .getShopDetails(id: shop!);
      ShopData shopData = ShopData.fromJson(result!.shop.toJson());
      state = state.copyWith(singleShop: shopData);

      fetchData(shopId: shop);
    } catch (_) {}
  }

  void fetchData({required String shopId}) async {
    await ref.read(shopVmProvider.notifier).getShopMetrics(shopId: shopId);
    final List<DeliveryRequestData>? requests = await ref
        .read(deliveryRequestVmProvider.notifier)
        .getRequests();

    final PaginatedResult<Order>? paginatedResult = await getOrders(
      shopId: shopId,
    );
    if (paginatedResult?.items != null && paginatedResult!.items.isNotEmpty) {
      final now = DateTime.now();
      //> get start of the week
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

      final filteredOrders = paginatedResult.items.where((order) {
        final createdAt = order.createdAt;
        return createdAt.isAfter(startOfWeek);
      }).toList();

      state = state.copyWith(orders: filteredOrders);
    }
    state = state.copyWith(isLoadingOrder: false);
    updateMetrics(requests: requests);
  }

  void updateMetrics({required List<DeliveryRequestData>? requests}) {
    if (requests != null) {
      state = state.copyWith(numberOfRequests: requests.length);
    }
  }

  Future<ShopDetailsModel?> getShopDetails({required String id}) async {
    try {
      final response = await ShopRepository.instance.getShopDetailsById(id);
      ShopDetailsModel? shop;
      if (response.success) {
        final data = response.data['data'];
        final result = ShopDetailsModel.fromJson(data);
        shop = result;
      }

      return shop;
    } catch (_) {
      return null;
    }
  }

  Future<PaginatedResult<Order>?> getOrders({required String shopId}) async {
    try {
      final orderRepository = ref.read(orderRepositoryProvider);
      final response = await orderRepository.getSellerOrders(
        shopId: shopId,
        page: 1,
      );
      List<Order> orders = [];
      bool hasNextPage = false;
      if (response.success) {
        OrdersResponse ordersResponse = OrdersResponse.fromJson(response.data);
        orders = ordersResponse.data.docs;
        hasNextPage = ordersResponse.data.hasNextPage;
      }
      return PaginatedResult<Order>(hasNextPage: hasNextPage, items: orders);
    } catch (_) {
      return null;
    } finally {}
  }

  // main endpoint to get seller paginated poduct --others will later be removed

  Future<PaginatedResult<SellerProduct>?> approvedWayaDeals({
    required int page,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await ShopRepository.instance
          .getSellerListedWayaDealProducts(
            shopId: state.singleShop!.id,
            page: page,
          );
      List<SellerProduct> sellerProducts = [];
      bool hasNextPage = false;
      if (response.success) {
       // print("success : ${response.message.toString()}");
        SellerProductResponseModel responseModel =
            SellerProductResponseModel.fromJson(response.data);
        sellerProducts = responseModel.data.products;
        hasNextPage = responseModel.data.pagination.hasNextPage ?? false;
      }
      return PaginatedResult(hasNextPage: hasNextPage, items: sellerProducts);
    } catch (e) {
     // print("error : ${e.toString()}");
      return null;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<PaginatedResult<SellerProduct>?> appliedWayaDeals({
    required int page,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await ShopRepository.instance.getSellerProducts(
        shopId: state.singleShop!.id,
        page: page,
      );
      List<SellerProduct> sellerProducts = [];
      bool hasNextPage = false;
      if (response.success) {
        SellerProductResponseModel responseModel =
            SellerProductResponseModel.fromJson(response.data);
        sellerProducts = responseModel.data.products
            .where((c) => c.wayagramDeal != null)
            .toList();
        hasNextPage = responseModel.data.pagination.hasNextPage ?? false;
      }
      return PaginatedResult(hasNextPage: hasNextPage, items: sellerProducts);
    } catch (_) {
      return null;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}
