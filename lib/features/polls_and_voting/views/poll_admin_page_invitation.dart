import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/core/utils/waya_navigation.dart';
import 'package:wayagram/features/group/widget/group_empty_state.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/features/polls_and_voting/views/poll_add_user_invitation.dart';
import 'package:wayagram/features/polls_and_voting/vm/create_poll_vm.dart';

class PollAdminPageInvitation extends ConsumerStatefulWidget {
  final String id;
  static const route = 'poll-admin-invitation-page';
  const PollAdminPageInvitation({super.key, required this.id});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SinglePageInvitationState();
}

class _SinglePageInvitationState extends ConsumerState<PollAdminPageInvitation>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(createPollVotingProvider.notifier).getPollMember(widget.id);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final viewModel = ref.watch(createPollVotingProvider);
    return WayaScaffold(
      backgroundColor: Theme.of(context).colorScheme.greyColor50,
      isLoading: viewModel.isLoading,
      isScrollable: false,
      title: 'Poll Invitation',
      appBarTrailing: Row(
        children: [
          InkWell(
            onTap: () {
              print("id ${widget.id}");
              //  WayaNav.to(PollViewAllInvitation(id: widget.id));
              WayaNav.to(PollAddUserInvitation(id: widget.id));
              // WayaNav.toNamed(
              //   PollViewAllInvitation.route,
              //   arguments: {"id": widget.id},
              // );
            },
            child: WayaAssets.icons.mAddMoment.svg(fit: BoxFit.none),
          ),
          Gap(30),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          viewModel.pollMemberDocs!.isEmpty
              ? GroupPageEmptyState(text: "You have not invite any user yet.")
              : ListView.builder(
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: viewModel.pollMemberDocs?.length,
                  itemBuilder: (_, index) {
                    final poll = viewModel.pollMemberDocs![index];
                    return Container(
                      height: 60.h,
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
                                    poll.userData?.profilePicture == null
                                    ? AssetImage(
                                        "assets/images/pages/image_placeholder.png",
                                      )
                                    : SafeImageUtils.safeNetworkImage(
                                        '${poll.userData?.profilePicture}',
                                      ),
                              ),
                              const Gap(10),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${poll.userData?.firstName} ${poll.userData?.lastName}',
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
                                    'Vote(s): ${poll.pollVotes}',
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
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
