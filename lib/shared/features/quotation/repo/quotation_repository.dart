import 'package:wayagram/core/service/api_service/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/service/repos/base_repository_riverpod.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/quotation/data/model/quotation_model.dart';
import 'package:wayagram/shared/features/quotation/model/default.dart';
import 'package:wayagram/shared/features/shop/resource/shop_resource.dart';

part 'quotation_repository.g.dart';

class QuotationRepository extends BaseRepositoryRiverpod {
  static const serviceUrl = WayaServiceUri.quotation;

  QuotationRepository(super.ref);

  Future<WayaRequestResponse> createBuyerRequest(CreateBuyerRequest payload) {
    return post("$serviceUrl/buyer/request", payload.toJson());
  }

  Future<WayaRequestResponse> getBuyerRequest([
    int limit = 10,
    int page = 1,
    String? status = "active",
    bool isUser = true,
  ]) {
    print(
      "$serviceUrl/buyer/requests?isUser=$isUser&page=$page&limit=$limit${status != null ? "&status=$status" : ""}",
    );
    return get(
      "$serviceUrl/buyer/requests?isUser=$isUser&page=$page&limit=$limit${status != null ? "&status=$status" : ""}",
    );
  }

  Future<WayaRequestResponse> retrieveBuyRequest(String id) {
    return get("$serviceUrl/buyer/request/retrieve/$id");
  }

  Future<WayaRequestResponse> retrieveBid(String id) {
    return get("$serviceUrl/vendor/bid/$id");
  }

  Future<WayaRequestResponse> verifyPaymentStatus(String id, bool value) {
    return patch("$serviceUrl/order/payment-status/$id", {"status": value});
  }

  Future<WayaRequestResponse> updateRequestAmount({
    required String id,
    String? amount,
  }) {
    final payload = {"id": id, "amount": amount};
    return patch('$serviceUrl/buyer/request/update-amount', payload);
  }

  Future<WayaRequestResponse> updateRequestUpperAmount({
    required String id,
    String? amount,
  }) {
    final payload = {"id": id, "amount": amount};
    return patch(
      '$serviceUrl/buyer/request/update-amount-upper-limit',
      payload,
    );
  }

  Future<WayaRequestResponse> updateCancelRequest({required String id}) {
    return patch('$serviceUrl/buyer/request/cancel', {"id": id});
  }

  Future<WayaRequestResponse> extendBidTime({
    required String id,
    required String time,
  }) {
    final payload = {"id": id, "time": time};
    return patch('$serviceUrl/buyer/request/extend-bid-end', payload);
  }

  Future<WayaRequestResponse> placeBid({
    required String requestId,
    required String vendorId,
    required double amount,
    required String shopId,
    required List<String> images,
    required String comment,
    required double? deliveryCost,
    required DateTime? deliveryDate,
  }) {
    final payload = {
      "requestId": requestId, //request id
      "vendorId": vendorId, // user id of the vendor placing the bid
      "bidAmount": amount, // amount
      "shopId": shopId, // shop id of the vendor
      "comment": comment, // Comment for the bid.
      if (deliveryDate != null)
        "deliveryDate": deliveryDate.toIso8601String(), // The delivery date.
      if (deliveryCost != null) "deliveryCost": deliveryCost, // delivery cost
    };
    return post('$serviceUrl/vendor/bid', payload);
  }

  Future<WayaRequestResponse> getAllAvailableQuotation([
    int limit = 10,
    int page = 1,
  ]) {
    return get(
      "$serviceUrl/vendor/quotations?limit=$limit&page=$page&shopId=${ShopResource.currentShop.id}",
    );
  }

  Future<WayaRequestResponse> getVendorQuotation(
    String shopId, [
    int limit = 10,
    int page = 1,
    String? category,
    String? status,
  ]) {
    return get(
      "$serviceUrl/vendor/my-quotations?shopId=$shopId&limit=$limit&page=$page${status != null ? '&status=$status' : ''}${category != null ? '&category=$category' : ''}",
    );
  }

  Future<WayaRequestResponse> getBidDashboard({required String shopId}) {
    return get("$serviceUrl/vendor/overview?shopId=$shopId");
  }

  Future<WayaRequestResponse> sendBidAction(BidActionModel action) {
    return patch('$serviceUrl/vendor/bid-response', action.toJson());
  }

  Future<WayaRequestResponse> retrieveOrder(String requestId) {
    return get("$serviceUrl/order/order/$requestId");
  }

  Future<WayaRequestResponse> trackDelivery({required String requestId}) {
    return get("$serviceUrl/order/track-delivery/$requestId");
  }

  Future<WayaRequestResponse> updateOrderStatus(String orderId, String status) {
    final payload = {"status": status};
    return patch('$serviceUrl/order/status/$orderId', payload);
  }

  Future<WayaRequestResponse> updatePickupStatus(
    String orderId,
    String status,
  ) {
    final payload = {"status": status};
    return patch('$serviceUrl/order/pickup-status/$orderId', payload);
  }

  Future<WayaRequestResponse> updateDeliveryStatus(
    String orderId,
    String status,
  ) {
    final payload = {"status": status};
    return patch('$serviceUrl/order/delivery-status/$orderId', payload);
  }

  Future<WayaRequestResponse> completeOrder({
    required String token,
    required String orderId,
  }) {
    final payload = {"token": token};
    return patch('$serviceUrl/order/complete/$orderId', payload);
  }

  Future<WayaRequestResponse> getSellerOrders(
    String shopId, [
    int limit = 10,
    int page = 1,
  ]) {
    print(
      "object1 ${"$serviceUrl/order/seller?limit=$limit&page=$page&shopId=$shopId"}",
    );
    return get(
      "$serviceUrl/order/seller?limit=$limit&page=$page&shopId=$shopId",
    );
  }

  Future<WayaRequestResponse> getBuyerOrders(
    String userId, [
    int limit = 10,
    int page = 1,
  ]) {
    print(
      "object1 ${"$serviceUrl/order/buyer?limit=$limit&page=$page&userId=$userId"}",
    );
    return get(
      "$serviceUrl/order/buyer?limit=$limit&page=$page&userId=$userId",
    );
  }

  Future<WayaRequestResponse> updateQuotationViewCount({
    required String buyerRequestId,
  }) {
    return post('$serviceUrl/quotation/buyer/view/$buyerRequestId', {});
  }
}

@riverpod
QuotationRepository quotationRepository(Ref ref) {
  return QuotationRepository(ref);
}
