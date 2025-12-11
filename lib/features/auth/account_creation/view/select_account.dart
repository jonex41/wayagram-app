import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:svg_flutter/svg.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/features/auth/account_creation/data/select_account_data.dart';
import 'package:wayagram/features/auth/account_creation/vm/select_account_vm.dart';

class SelectAccount extends ConsumerWidget {
  final Function(SelectAccountData type) goToNextTab;
  const SelectAccount({super.key, required this.goToNextTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final viewModel = ref.watch(selectAccountProvider.notifier);
    final type = ref.watch(selectAccountProvider2);
    final wayaTheme = Theme.of(context);
    final accountTypes = ref.watch(selectAccountTypesProvider);

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Select Account Type", style: WayaTextStyles.titleLarge),
        const Gap(5),
        Text(
          "Which type of account do you want to \n create",
          style: WayaTextStyles.hintStyle,
        ),
        const Gap(20),
        accountTypes.when(
          data: (accounts) => ListView.builder(
            itemCount: accounts.length,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              return Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      ref.read(selectAccountProvider2.notifier).state =
                          accounts[index];
                      // selectAccountProvider2(accounts[index]);
                      // viewModel.getSelectedType();
                    },
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: type != null && accounts[index].type == type.type
                            ? wayaTheme.colorScheme.primary75
                            : wayaTheme.colorScheme.greyColor100,
                        border: Border.all(
                          color:
                              type != null && accounts[index].type == type.type
                              ? wayaTheme.colorScheme.customPrimary
                              : wayaTheme.colorScheme.greyColor100,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SvgPicture.asset(accounts[index].avatar),
                          const Gap(10),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                accounts[index].title,
                                style: wayaTheme.textTheme.titleMedium,
                              ),
                              const Gap(3),
                              Text(
                                accounts[index].description,
                                textAlign: TextAlign.start,
                                style: wayaTheme.textTheme.hintStyle,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Gap(20),
                ],
              );
            },
          ),
          error: (e, stack) => _buildAccountLoadingState(context: context),
          loading: () => _buildAccountLoadingState(context: context),
        ),
        const Gap(50),
        WayaButton(
          callback: type != null
              ? () async {
                  goToNextTab(type);
                }
              : null,
          text: "Continue",
        ),
      ],
    );
  }

  Widget _buildAccountLoadingState({required BuildContext context}) {
    final wayaTheme = Theme.of(context);
    return ListView.builder(
      shrinkWrap: true,
      itemCount: 2,
      itemBuilder: (context, index) {
        return Column(
          children: [
            Container(
              width: double.infinity,
              height: 100,
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: wayaTheme.colorScheme.scaffoldColor,
                border: Border.all(color: wayaTheme.colorScheme.greyColor100),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: wayaTheme.colorScheme.greyColor100,
                    ),
                  ),
                  const Gap(10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //
                      Container(
                        width: 100,
                        height: 20,
                        decoration: BoxDecoration(
                          color: wayaTheme.colorScheme.greyColor100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),

                      //
                      const Gap(3),

                      //
                      Container(
                        width: 200,
                        height: 20,
                        decoration: BoxDecoration(
                          color: wayaTheme.colorScheme.greyColor100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Gap(20),
          ],
        );
      },
    );
  }
}
