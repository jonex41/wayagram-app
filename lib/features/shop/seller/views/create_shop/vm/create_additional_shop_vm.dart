import 'dart:io';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/components/waya_snackbar.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/account_creation/data/model/location_response_model.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/shop/seller/data/model/create_shop_state.dart';
import 'package:wayagram/features/shop/data/repo/shop_repository.dart';
import 'package:wayagram/features/auth/data/repo/auth_repository.dart';
import 'package:wayagram/features/shop/seller/data/model/shop_response_model.dart';
import 'package:wayagram/features/shop/seller/vm/manage_shop_vm.dart';
import 'package:wayagram/shared/features/file/repo/waya_file_repository.dart';

part 'create_additional_shop_vm.g.dart';

@riverpod
class CreateAdditionalShopVm extends _$CreateAdditionalShopVm {
  @override
  CreateShopState build() {
    return CreateShopState(isLoading: false);
  }

  Future<void> selectState(Select value) async {
    String finalState = state.state;
    state = state.copyWith(state: value.label);
    if (finalState.isNotEmpty && value.label != finalState) {
      state.copyWith(lgas: []);
      state = state.copyWith(lga: '');
    }
    await fetchLGA(value.value, 'NG');
  }

  void selectLGA(Select value) {
    state = state.copyWith(lga: value.value);
  }

  void reset() {
    state = CreateShopState();
  }

  Future<void> createSellerShop(
    String name,
    String phone,
    String email,
    String address,
    String description,
  ) async {
    try {
      if ((state.image == null && !state.isEditingMode) ||
          state.isEditingMode && state.url == null) {
        return WayaSnackBar.showToast('Please add Shop Logo');
      }
      state = state.copyWith(
        name: name,
        email: email,
        phone: phone,
        address: address,
        description: description,
      );
      state = state.copyWith(isLoading: true);
      if (state.image != null) {
        String? url =
            await WayaFileRepository.instance.uploadFile(state.image!);
        state = state.copyWith(logo: url);
      }
      state = state.copyWith(vendorId: ConversationState.self.id);
      final response = state.isEditingMode
          ? await ShopRepository.instance
              .editShop(state.createShopModel, state.shopId)
          : await ShopRepository.instance.createShop(state.createShopModel);

      if (response.success) {
        reset();
        await ref.read(manageShopVmProvider.notifier).getSellerShops();
        WayaNav.goBack();
      } else {
        WayaSnackBar.showToast(response.message ?? 'Failed to create shop');
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<List<Select>?> fetchStates() async {
    try {
      final authRepository = ref.watch(authRepositoryProvider);
      final response = await authRepository.getAllStates();
      List<Select>? states;
      if (response.success) {
        StatesResponseModel responseModel =
            StatesResponseModel.fromJson(response.data);

        final List<Select> allStates = responseModel.data.map((val) {
          return Select(label: val.name, value: val.isoCode);
        }).toList();
        states = allStates;
        state = state.copyWith(states: allStates);
      }

      return states;
    } catch (_) {
      return null;
    }
  }

  Future<void> fetchLGA(String stateCode, String countryCode) async {
    try {
      final authRepository = ref.watch(authRepositoryProvider);
      final response = await authRepository.getAllLGA(
          stateCode: stateCode, countryCode: countryCode);

      if (response.success) {
        LGAResponseModel responseModel =
            LGAResponseModel.fromJson(response.data);

        final List<Select> lgas = responseModel.data.lgas.map((val) {
          return Select(label: val, value: val);
        }).toList();
        state = state.copyWith(lgas: lgas);
      }
    } catch (_) {}
  }

  void uploadFile(File file) {
    state = state.copyWith(
      image: file,
    );

    if (state.isEditingMode) {
      state = state.copyWith(url: null);
    }
  }

  void initializeEdit(ShopData singleShop) {
    state = state.copyWith(
        isEditingMode: true,
        phone: singleShop.phone,
        email: singleShop.email,
        description: singleShop.description,
        name: singleShop.name,
        lga: singleShop.lga,
        shopId: singleShop.id,
        state: singleShop.state,
        url: singleShop.logo,
        logo: singleShop.logo,
        address: singleShop.address);
  }
}
