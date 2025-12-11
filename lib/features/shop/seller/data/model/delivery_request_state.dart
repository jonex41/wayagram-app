import 'package:wayagram/features/shop/seller/data/model/delivery_request_response_model.dart';

class DeliveryRequestState {
  final bool isLoading;
  final List<DeliveryRequestData> deliveryRequests;

  DeliveryRequestState({
    this.deliveryRequests = const [],
    this.isLoading = false,
  });

  DeliveryRequestState copyWith({
    bool? isLoading,
    String? searchText,
    List<DeliveryRequestData>? deliveryRequest,
  }) {
    return DeliveryRequestState(
      deliveryRequests: deliveryRequest ?? deliveryRequests,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
