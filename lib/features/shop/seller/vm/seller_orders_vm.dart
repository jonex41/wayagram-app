import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/data/local_data_source.dart';
import 'package:wayagram/features/shop/data/model/shop_state.dart';
import 'package:wayagram/features/shop/order/data/model/order_response_model.dart';
import 'package:wayagram/features/shop/order/data/repo/order_repository.dart';
import 'package:wayagram/features/shop/seller/data/model/manage_shop_state.dart';

part 'seller_orders_vm.g.dart';

class SellerOrdersState {
  final List<SalesMetric> salesMetric;
  final String shopId;

  SellerOrdersState({this.salesMetric = const [], this.shopId = ''});

  SellerOrdersState copyWith({List<SalesMetric>? salesMetric, String? shopId}) {
    return SellerOrdersState(
      salesMetric: salesMetric ?? this.salesMetric,
      shopId: shopId ?? this.shopId,
    );
  }
}

List<SalesMetric> orderMetrics = [
  SalesMetric(
    title: "Pending Orders",
    metrics: "0",
    color: Color(0xffFEF6E7),
  ),
  SalesMetric(
    title: "Delivered Orders",
    metrics: "0",
    color: Color(0xffE3EFFC),
  ),
  SalesMetric(title: "Shipped Orders", metrics: "0", color: Color(0xFFF6E8E7)),
];

@riverpod
class SellerOrdersVm extends _$SellerOrdersVm {
  @override
  SellerOrdersState build() {
    return SellerOrdersState();
  }

  void getShopId(String id) {
    state = state.copyWith(shopId: id);
  }

  Future<PaginatedResult<Order>?> getPendingOrders({required int page}) async {
    try {
      String shopId = WayaLocalDataSource.instance.getShopId();
      final response = await ref
          .read(orderRepositoryProvider)
          .getSellerOrders(shopId: shopId, page: page, status: "pending");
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

  Future<Order?> getSellerSingleOrder({required String orderId}) async {
    try {
      String shopId = WayaLocalDataSource.instance.getShopId();
      final response = await ref
          .read(orderRepositoryProvider)
          .getSellerOrder(shopId: shopId, orderId: orderId);
      Order? order;
      print("object ${response.message}");
      if (response.success) {
        print("object ${response.data}");
        OrdersResponse ordersResponse = OrdersResponse.fromJson(response.data);
        order = ordersResponse.data.docs.isNotEmpty
            ? ordersResponse.data.docs[0]
            : null;
      }
      return order;
    } catch (e) {
      print("object ${e}");
      return null;
    } finally {}
  }

  Future<PaginatedResult<Order>?> getCompletedOrders({
    required int page,
  }) async {
    try {
      String shopId = WayaLocalDataSource.instance.getShopId();
      final response = await ref
          .read(orderRepositoryProvider)
          .getSellerOrders(shopId: shopId, page: page, status: "completed");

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

  Future<PaginatedResult<Order>?> getCancelledOrders({
    required int page,
  }) async {
    try {
      String shopId = WayaLocalDataSource.instance.getShopId();
      final response = await ref
          .read(orderRepositoryProvider)
          .getSellerOrders(shopId: shopId, page: page, status: "cancelled");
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
}
