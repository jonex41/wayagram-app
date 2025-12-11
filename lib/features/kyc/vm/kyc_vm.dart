import 'dart:io';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/data/secure_data_source.dart';
import 'package:wayagram/features/auth/account_creation/data/model/business_account_model.dart';
import 'package:wayagram/features/auth/add_business_account/vm/add_business_account_vm.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/donation/model/kyc_model.dart';
import 'package:wayagram/features/general_settings/profile/data/repo/profile_repo.dart';
import 'package:wayagram/features/kyc/data/repo/kyc_repository.dart';
import 'package:wayagram/features/kyc/state/kyc_state.dart';

part 'kyc_vm.g.dart';

@riverpod
class KycVm extends _$KycVm {
  @override
  KycState build() {
    return KycState();
  }

  void reset() {
    state = KycState();
  }

  void addFile(File file) {
    state = state.copyWith(kycImage: [
      DocType(file: file, type: "kyc-image", name: file.path.split('/').last)
    ]);
  }

  void removeFile() {
    List<DocType> e = List.from(state.kycImage);
    e = e.where((i) => i.type != 'kyc-image').toList();
    state = state.copyWith(kycImage: e);
  }

  Future<void> getMyKYC() async {
    BusinessAccountData? businessData;
    try {
      state = state.copyWith(isLoading: true);

      final businessProfile = await ref
          .watch(profileRepositoryProvider)
          .getBusinessDataRepo(userId: ConversationState.self.id);
      final secureDataSource = WayaSecureDataSource();
      if (businessProfile.success) {
        businessData =
            BusinessAccountData.fromJson(businessProfile.data['data']);
        await secureDataSource.saveBusinessId(businessData.id);
      } else {
        state = state.copyWith(notBusiness: true);
        return;
      }

      final response = await ref
          .watch(kycRepositoryProvider)
          .getMyKYC(ConversationState.self.id);
      state = state.copyWith(isLoading: false);

      if (response.success) {
        KycModel responseModel = KycModel.fromJson(response.data);
        state = state.copyWith(
            kycStatus: responseModel.data?.status,
            date: responseModel.data?.createdAt,
            notBusiness: false,
            reason: responseModel.data?.reasons ?? '');
      } else {
        state = state.copyWith(kycStatus: 'NO KYC', isLoading: false);
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}
