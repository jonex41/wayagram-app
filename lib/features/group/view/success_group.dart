import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/account_creation/view/loading_state.dart';
import 'package:wayagram/features/group/vm/group_vm.dart';

class SuccessGroup extends ConsumerStatefulWidget {
  static const route = '/successGroup';
  const SuccessGroup({
    super.key,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SuccessGroupState();
}

class _SuccessGroupState extends ConsumerState<SuccessGroup> {
  bool sel = false;

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(groupVmProvider);
    final wayaTheme = Theme.of(context);
    return WayaScaffold(
      removeAppBar: false,
      isLoading: viewModel.isLoading,
      isScrollable: false,
      automaticallyImplyLeading: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Gap(50),
          Center(
              child: Image.asset(
            'assets/images/pages/team.png',
            height: 160.h,
          )),
          const Gap(50),
          Text(
            'Group Created Successfully',
            style: wayaTheme.textTheme.bodyMedium?.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
              color: WayaColors.black,
            ),
          ),
          const Gap(10),
          Text(
            'Great news! Your Group has been successfully\ncreated and you can manage it anytime in the\nGroups section.',
            style: wayaTheme.textTheme.bodyMedium?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: WayaColors.greyColor500,
            ),
            textAlign: TextAlign.center,
          ),
          const Gap(150),
          WayaButton(
            callback: !viewModel.isLoading
                ? () {
                    WayaNav.replaceNamed("/groups", arguments: {'index': 2});
                  }
                : null,
            centerWidget: LoadingState(
                loading: viewModel.isLoading, text: 'Manage Group'),
            height: 50.h,
          ),
        ],
      ),
    );
  }
}
