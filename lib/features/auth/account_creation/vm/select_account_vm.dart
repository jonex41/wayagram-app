import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/features/auth/account_creation/data/select_account_data.dart';
import 'package:wayagram/features/auth/data/repo/auth_repository.dart';

part 'select_account_vm.g.dart';
final selectAccountProvider2 = StateProvider<SelectAccountData?>((ref) {
  return null;
});
// class AccountState {
//   SelectAccountData? selectedType;

//   AccountState({this.selectedType});

//   AccountState copyWith({SelectAccountData? selectedType}) {
//     return AccountState(selectedType: selectedType ?? this.selectedType);
//   }
// }

// final selectAccountProvider2 = StateProvider<SelectAccountData?>((ref) {
//   return null;
// });

// @riverpod
// class SelectAccount extends _$SelectAccount {
//   @override
//   AccountState build() {
//     return AccountState();
//   }

//   // void setSelectedType(SelectAccountData account) {
//   //   print("selected account type: ${account.toJson()}");
//   //   state = state.copyWith(selectedType: account);
//   // }

//   // SelectAccountData? getSelectedType() {
//   //   print("selected account type new: ${state.selectedType?.toJson()}");
//   //   return state.selectedType;
//   // }
// }

@riverpod
class SelectAccountTypes extends _$SelectAccountTypes {
  @override
  Future<List<SelectAccountData>> build() async {
    return await fetchAccountType();
  }

  Future<List<SelectAccountData>> fetchAccountType() async {
    final authRepository = ref.watch(authRepositoryProvider);
    final response = await authRepository.getAccountType();

    if (response.success) {
      final accountTypes = response.data['data'] as List;
      try {
        final accountData = selectAccountData
            .map(
              (item) => SelectAccountData(
                avatar: item.avatar,
                title: item.title,
                description: item.description,
                type: item.type,
                id: accountTypes
                    .cast<Map<String, dynamic>>()
                    .firstWhere(
                      (element) => element['name'] == item.type,
                      orElse: () => {'id': item.id},
                    )['id']
                    .toString(),
              ),
            )
            .toList();
        return accountData;
      } catch (e) {
        return selectAccountData;
      }
    } else {
      return selectAccountData;
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}
