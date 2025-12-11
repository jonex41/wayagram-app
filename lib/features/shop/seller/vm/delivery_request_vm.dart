import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/features/shop/cart/data/repo/cart_repository.dart';
import 'package:wayagram/features/shop/seller/data/model/delivery_request_state.dart';
import 'package:wayagram/features/shop/seller/vm/manage_shop_vm.dart';
import 'package:wayagram/features/shop/seller/data/model/delivery_request_response_model.dart';

part 'delivery_request_vm.g.dart';

@riverpod
class DeliveryRequestVm extends _$DeliveryRequestVm {
  @override
  DeliveryRequestState build() {
    return DeliveryRequestState();
  }

  Future<List<DeliveryRequestData>?> getRequests() async {
    try {
      final shopId = ref.watch(manageShopVmProvider).singleShop?.id;
      final cartRepo = ref.watch(cartRepositoryProvider);
      final response = await cartRepo.getPendingDelivery(id: shopId!);

      List<DeliveryRequestData> requests = [];
      if (response.success) {
        DeliveryRequestResponseModel responseModel =
            DeliveryRequestResponseModel.fromJson(response.data);
        requests = responseModel.data;
        state = state.copyWith(deliveryRequest: requests);
      }
      return requests;
    } catch (e) {
      print("object error $e");
      return null;
    }
  }

  List<DeliveryRequestData> filteredRequests(String searchText) {
    if (state.deliveryRequests.isEmpty) return [];
    return state.deliveryRequests.where((req) {
      if (searchText.isNotEmpty) {
        final query = searchText.toLowerCase();
        return req.userId.contains(query);
      }

      return true;
    }).toList();
  }
}
