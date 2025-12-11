import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/padding_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/core/utils/waya_navigation.dart';
import 'package:wayagram/features/group/widget/group_empty_state.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/features/polls_and_voting/views/poll_add_user_invitation.dart';
import 'package:wayagram/features/polls_and_voting/views/poll_detail_screen.dart';
import 'package:wayagram/features/polls_and_voting/vm/create_poll_vm.dart';

class PollViewAllInvitation extends ConsumerStatefulWidget {
  static const route = '/poll_view_invitation';
  final String id;
  const PollViewAllInvitation({required this.id, super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _UserPageInvitationState();
}

class _UserPageInvitationState extends ConsumerState<PollViewAllInvitation>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(createPollVotingProvider.notifier).getPollInvitation();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final viewModel = ref.watch(createPollVotingProvider);
    return WayaScaffold(
      onRefresh: () async {
        await ref.read(createPollVotingProvider.notifier).getPollInvitation();
      },
      backgroundColor: Theme.of(context).colorScheme.greyColor50,
      isLoading: viewModel.isLoading,
      isScrollable: false,
      title: 'Poll Invitation(s)',

      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gap(10),
          viewModel.pollUserMemberDocs!.isEmpty
              ? GroupPageEmptyState(text: "You don't have any invitation yet")
              : ListView.builder(
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: viewModel.pollUserMemberDocs?.length,
                  itemBuilder: (_, index) {
                    final poll = viewModel.pollUserMemberDocs![index];
                    return GestureDetector(
                      onTap: () {
                        WayaNav.to(PollDetailScreen(id: '${poll.id}'));
                      },
                      child: Container(
                        height: 80.h,
                        margin: EdgeInsets.only(bottom: 8),
                        padding: EdgeInsets.only(left: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Gap(10),
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: WayaColors.greyColor100,
                                  backgroundImage:
                                      SafeImageUtils.safeNetworkImage(
                                        '${poll.poll?.url}',
                                      ),
                                ),
                                const Gap(10),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${poll.poll?.description?.capitalizeFirst}',
                                      style: wayaTheme.textTheme.bodyMedium!
                                          .wayaCopyWith(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.black,
                                          ),
                                    ),
                                    const Gap(5),
                                    Text(
                                      '${viewModel.voteCount} ${viewModel.voteCount == '0' || viewModel.voteCount == '1' ? 'Vote' : 'Votes'} • ${viewModel.hoursLeft} hours remaining',

                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .wayaCopyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.greyColor500,
                                          ),
                                    ),
                                  ],
                                ),
                                Spacer(),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
