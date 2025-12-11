import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/components/waya_snackbar.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/shop/order/data/repo/order_repository.dart';
import 'package:wayagram/features/shop/seller/views/dialogs/update_status.dart';
import 'package:wayagram/features/shop/order/data/model/order_state.dart';
import 'package:wayagram/features/shop/seller/views/manage_shop/manage_shop.dart';
import 'package:wayagram/features/shop/seller/views/dialogs/rejection_reason.dart';

part 'seller_order_detail_vm.g.dart';

class SellerOrderDetailState {
  final String orderStatus;
  final String delivery;

  const SellerOrderDetailState({
    this.orderStatus = "",
    this.delivery = "",
  });

  SellerOrderDetailState copyWith({
    String? orderStatus,
    String? delivery,
  }) {
    return SellerOrderDetailState(
      orderStatus: orderStatus ?? this.orderStatus,
      delivery: delivery ?? this.delivery,
    );
  }
}

@riverpod
class SellerOrderDetailVm extends _$SellerOrderDetailVm {
  @override
  SellerOrderDetailState build() {
    return const SellerOrderDetailState();
  }

  Future<void> updateOrder(
    String status,
    String orderId,
    String shopId,
  ) async {
    state = state.copyWith(orderStatus: status);
    try {
      final orderRepository = ref.read(orderRepositoryProvider);
      final response = await orderRepository.pickupStatusUpdate(
          orderId: orderId, status: status, shopId: shopId);

      if (response.success) {
        WayaSnackBar.showToast("Pickup status updated");
        WayaNav.replaceNamed(ManageShop.route, arguments: shopId);
      } else {
        if (response.data['responseCode'] == 704) {
          WayaSnackBar.showToast("Access not granted by the shop owner");
        }
      }
    } catch (_) {}
  }

  Future<void> updateDelivery(
    String status,
    String orderId,
    String shopId,
  ) async {
    state = state.copyWith(delivery: status);
    try {
      final orderRepository = ref.read(orderRepositoryProvider);
      final response = await orderRepository.deliveryStatusUpdate(
          orderId: orderId, status: status, shopId: shopId);

      if (response.success) {
        WayaSnackBar.showToast("Delivery status updated");
        WayaNav.replaceNamed(ManageShop.route, arguments: shopId);
      } else {
        if (response.data['responseCode'] == 704) {
          WayaSnackBar.showToast("Access not granted by the shop owner");
        }
      }
    } catch (_) {}
  }

  Future<void> rejectOrder(
      BuildContext context, String orderId, String shopId) async {
    WayaUtils.showNotice(
        context: context,
        buttonText: 'Reject Order',
        secondButtonText: 'Cancel',
        title: 'Confirm your Action',
        message:
            'Please confirm whether you’d like to reject. This will update the order status for the buyer.',
        onPress: () async {
          WayaNav.goBack();
          await WayaUtils.showModalSheet(context,
              child: RejectionReason(orderId: orderId, shopId: shopId));
        },
        onCancel: () {
          WayaNav.goBack();
        },
        icon: Image.asset('assets/images/d-code-invalid.png'));
  }

  //> to be revamped

  Future<void> updateOrderStatus(
      {required String shopId,
      String? current,
      required BuildContext context,
      required String orderId}) async {
    final currentStatus = current ?? 'pending';
    state = state.copyWith(orderStatus: currentStatus);
    final response = await WayaUtils.showModalSheet(context,
        child: UpdateStatus(
            currentStatus: state.orderStatus,
            title: "Update Pickup Status",
            subTtile:
                "Choose the new pickup status you want this order to display for both you and the buyer",
            statuses: pickupStatus,
            cta: "Choose new order status"));
    updateOrder(response, orderId, shopId);
  }

  Future<void> updateDeliveryStatus(
      {required String shopId,
      String? current,
      required BuildContext context,
      required String orderId}) async {
    final currentDelivery = current ?? 'pending';
    state = state.copyWith(delivery: currentDelivery);
    final response = await WayaUtils.showModalSheet(context,
        child: UpdateStatus(
            currentStatus: state.delivery,
            title: "Update Delivery Status",
            subTtile:
                "Choose the new delivery status you want this order to display for both you and the buyer",
            statuses: deliveryStatus,
            cta: "Choose new delivery status"));

    updateDelivery(response, orderId, shopId);
  }
}
