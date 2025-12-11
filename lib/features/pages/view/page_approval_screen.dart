import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/group/vm/group_vm.dart';
import 'package:wayagram/features/group/widget/group_empty_state.dart';
import 'package:wayagram/features/group/widget/join_request_widget.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/features/pages/widget/page_join_request_card.dart';

import '../../../core/theme/waya_colors.dart';

class PageApprovalScreen extends ConsumerStatefulWidget {
  final String pageId;
  const PageApprovalScreen({super.key, required this.pageId});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ApprovalScreenState();
}

class _ApprovalScreenState extends ConsumerState<PageApprovalScreen>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      print("hello cook ");
      ref.read(pageVmProvider.notifier).getJoinRequest(widget.pageId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final viewModel = ref.watch(pageVmProvider);
    final request = ref.watch(pageVmProvider.notifier);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      color: wayaTheme.colorScheme.greyColor50,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gap(20.h),
          Text(
            'Pending Approvals',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: WayaColors.greyColor600,
              fontFamily: WayaConstants.fontFamily,
            ),
          ),
          Gap(10.h),
          if (viewModel.joinRequestDocs!.isEmpty)
            GroupPageEmptyState(text: "You don't have approvals yet")
          else
            ListView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: viewModel.joinRequestDocs?.length,
              itemBuilder: (_, index) {
                final joinRequest = viewModel.joinRequestDocs![index];
                print("fddfd ${joinRequest.followerId}");
                return PageJoinRequestCard(
                  reject: () => request.rejectRequest(
                    context,
                    '${joinRequest.followerId}',
                    widget.pageId,
                  ),
                  accept: () => request.approveRequest(
                    context,
                    '${joinRequest.followerId}',
                    widget.pageId,
                  ),
                  joinRequest: joinRequest,
                );
              },
            ),
        ],
      ),
    );
  }
}
