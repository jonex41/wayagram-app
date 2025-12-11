import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/features/auth/account_creation/data/model/business_account_model.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/shop/seller/data/model/create_shop_model.dart';
import 'package:wayagram/features/shop/seller/data/model/create_shop_state.dart';
import 'package:wayagram/features/shop/data/repo/shop_repository.dart';
import 'package:wayagram/features/shop/seller/vm/manage_shop_vm.dart';

part 'create_shop_vm.g.dart';

@riverpod
class CreateShopVm extends _$CreateShopVm {
  @override
  CreateShopState build() {
    return CreateShopState(isLoading: false);
  }

  Future<void> createSellerShop({BusinessAccountData? business}) async {
    try {
      state = state.copyWith(isLoading: true);

      if (business != null) {
        final createShop = CreateShopModel(
            name: business.name,
            description: 'Description',
            address: business.address,
            phone: ConversationState.self.phoneNumber ?? '',
            email: ConversationState.self.email ?? '',
            logo:
                "https://res.cloudinary.com/dkdrbjfdt/image/upload/v1742170216/m-shop_jcpp32.svg",
            vendorId: ConversationState.self.id,
            lga: business.lga,
            state: business.state,
            country: "Nigeria");

        final response = await ShopRepository.instance.createShop(createShop);

        state = state.copyWith(isLoading: false);

        if (response.success) {
          await ref.read(manageShopVmProvider.notifier).refreshShops();
        }
      }
    } catch (_) {
      return;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}
