import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/padding_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/features/activity_logs/widget/activity_logs_empty_state.dart';
import 'package:wayagram/features/polls_and_voting/vm/create_poll_vm.dart';

class InActivePolls extends ConsumerStatefulWidget {
  final bool isExpanded;
  const InActivePolls({super.key, this.isExpanded = false});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _InActivePollsState();
}

class _InActivePollsState extends ConsumerState<InActivePolls> {
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(createPollVotingProvider.notifier).getInActivePolls(1);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(createPollVotingProvider);
    final wayaTheme = Theme.of(context);

    return viewModel.inActivePolls.isEmpty
        ? ActivityLogsEmptyState(text: "You don'\t have any completed polls")
        : Column(
            children: [
              //  Text("Header Above"),
              SizedBox(
                height: context.height / 1.99,
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  //  physics: const AlwaysScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: viewModel.inActivePolls.length,
                  itemBuilder: (context, index) {
                    final poll = viewModel.inActivePolls[index];
                    int daysLeft = DateTime.parse(
                      '${poll.endDate}',
                    ).difference(DateTime.parse('${poll.startDate}')).inHours;

                    DateTime expirationDate = DateTime.parse("${poll.endDate}");
                    DateTime currentDate = DateTime.now();

                    return Container(
                      margin: EdgeInsets.only(bottom: 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundImage:
                                    SafeImageUtils.safeNetworkImage(
                                      '${poll.userData?.profilePicture}',
                                    ),
                                radius: 10,
                                backgroundColor:
                                    wayaTheme.colorScheme.greyColor200,
                              ),
                              const Gap(3),
                              Text(
                                '${poll.userData?.firstName} ${poll.userData?.lastName}',
                                style: wayaTheme.textTheme.titleLarge,
                              ),
                              const Gap(3),
                              Text(
                                ' • ${WayaHelpers.formatTimeAgo('${poll.createdAt}')}',
                                style: Theme.of(context).textTheme.bodyMedium!
                                    .wayaCopyWith(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.greyColor500,
                                    ),
                              ),
                              Spacer(),
                              PopupMenuButton(
                                onSelected: (value) {},
                                iconColor: wayaTheme.colorScheme.greyColor400,
                                position: PopupMenuPosition.under,
                                itemBuilder: (context) {
                                  return [
                                    PopupMenuItem<int>(
                                      value: 0,
                                      child: _buildActionNav(
                                        context: context,
                                        onTap: () {
                                          WayaNav.goBack();
                                          SharePlus.instance.share(
                                            ShareParams(
                                              text: WayaValueHelper.getShareableUrl(
                                                WayaAppRoutes.getPollDetailsPage(
                                                  '${poll.id}',
                                                ),
                                              ),
                                              subject: 'Share Poll',
                                            ),
                                          );
                                        },
                                        asset: WayaAssets.icons.genSet.share
                                            .svg(
                                              fit: BoxFit.none,
                                              height: 20,
                                              colorFilter: ColorFilter.mode(
                                                WayaColors.greyColor600,
                                                BlendMode.srcIn,
                                              ),
                                            ),
                                        text: " Share Poll link",
                                        color:
                                            wayaTheme.colorScheme.customBlack,
                                      ),
                                    ),
                                    PopupMenuItem<int>(
                                      value: 1,
                                      child: _buildActionNav(
                                        context: context,
                                        onTap: () {
                                          ref
                                              .read(
                                                createPollVotingProvider
                                                    .notifier,
                                              )
                                              .deletePoll(
                                                context,
                                                postId: '${poll.id}',
                                              );
                                          WayaNav.goBack();
                                        },
                                        asset: SvgPicture.asset(
                                          'assets/images/pages/delete.svg',
                                          colorFilter: ColorFilter.mode(
                                            wayaTheme.colorScheme.error500,
                                            BlendMode.srcIn,
                                          ),
                                          height: 16,
                                        ),
                                        text: "  Delete Poll",
                                        color: wayaTheme.colorScheme.error500,
                                      ),
                                    ),
                                  ];
                                },
                                child: Image.asset(
                                  'assets/images/polls/menu.png',
                                  height: 32.h,
                                ),
                              ),
                            ],
                          ),
                          const Gap(10),

                          Text(
                            "${poll.question?.toLowerCase().capitalizeFirst}",
                            style: wayaTheme.textTheme.titleLarge,
                          ),
                          const Gap(3),
                          /* if(poll.choices != null)
                          ...poll.choices!.map((e)=>
                              Text(
                                '${poll.description?.toLowerCase().capitalizeFirst}',
                                style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: Theme.of(context).colorScheme.greyColor500 ),
                              ),),*/
                          if (poll.description != null)
                            Text(
                              '${poll.description?.capitalizeFirst}',
                              style: Theme.of(context).textTheme.bodyMedium!
                                  .wayaCopyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.greyColor500,
                                  ),
                            ),

                          const Gap(10),
                          Text(
                            '${poll.voteCount} ${poll.voteCount == 0 || poll.voteCount == 1 ? 'Vote' : 'Votes'} •  0 hours remaining',
                            style: Theme.of(context).textTheme.bodyMedium!
                                .wayaCopyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.greyColor500,
                                ),
                          ),
                          const Gap(10),

                          Column(
                            children: [
                              if (poll.choices != null)
                                ...poll.choices!.map(
                                  (e) => presImage(
                                    '${e.imageUrl}',
                                    '${e.text?.toLowerCase().capitalizeFirst}',
                                    context,
                                    true,
                                    '${poll.feePerVote}',
                                    e.id,
                                    e.pollId,
                                    e.text,
                                    poll.url,
                                    () {
                                      if (currentDate.isAfter(expirationDate)) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'The poll has ended.',
                                              style: TextStyle(
                                                fontFamily:
                                                    WayaConstants.fontFamily,
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                            backgroundColor: WayaColors.primary,
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      } else {}
                                    },
                                  ),
                                ),
                            ],
                          ),
                          const Gap(10),
                          WayaButton(
                            callback: () {
                              WayaNav.toNamed(
                                '/poll-dashboard',
                                arguments: {
                                  'id': '${poll.id}',
                                  'endDate': '${poll.endDate}',
                                },
                              );
                            },
                            text: 'Manage Poll',
                          ),
                          //)
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
  }

  Widget userIm(BuildContext ctx, net) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            ClipOval(
              child: Image(
                image: SafeImageUtils.safeNetworkImageProvider(net),
                loadingBuilder:
                    (
                      BuildContext context,
                      Widget child,
                      ImageChunkEvent? loadingProgress,
                    ) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.white,
                        height: MediaQuery.of(ctx).size.height / 9,
                        width: MediaQuery.of(ctx).size.height / 9,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: CircularProgressIndicator(
                              color: WayaColors.primary.withValues(alpha: 0.5),
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                            .toInt()
                                  : null,
                            ),
                          ),
                        ),
                      );
                    },
                errorBuilder: (context, exception, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: WayaColors.primary,
                      border: Border.all(color: Colors.white),
                    ),
                    height: MediaQuery.of(ctx).size.height / 9,
                    width: MediaQuery.of(ctx).size.height / 9,
                    child: Center(
                      child: Image.asset(
                        'assets/images/home/profile_icon.png',
                        height: 60.h,
                        width: 70.w,
                      ),
                      //Text('Image\nError', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 8)),
                    ),
                  );
                },
                fit: BoxFit.cover,
                height: MediaQuery.of(ctx).size.height / 8,
                width: MediaQuery.of(ctx).size.height / 8,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget presImage(
    String img,
    String name,
    BuildContext ctx,
    bool chk,
    String? voteFee,
    String? choiceId,
    String? pollId,
    String? candidateName,
    String? votingLink,
    Function()? onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        splashColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        onTap: onTap,
        //     (){
        //   WayaUtils.showModalSheet(
        //     ctx,
        //     child: VoteOptionModal(voteFee: voteFee,choiceId: choiceId, pollId: pollId,candidateName: candidateName,
        //     votingLink:votingLink ,),
        //   );
        // },
        child: Container(
          padding: EdgeInsets.only(left: 20.w, bottom: 0),
          height: 60.h,
          decoration: BoxDecoration(
            border: Border.all(color: WayaColors.primary600),
            borderRadius: BorderRadius.circular(12),
          ),
          child: chk
              ? Row(
                  children: [
                    WayaImage(
                      imageUrl: img,
                      height: 44.h,
                      width: 59.w,
                      radius: BorderRadius.circular(4),
                    ),
                    const Gap(30),
                    Expanded(
                      flex: 3,
                      child: Text(
                        name,
                        style: Theme.of(ctx).textTheme.bodyMedium!.wayaCopyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(ctx).colorScheme.primary600,
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      style: Theme.of(ctx).textTheme.bodyMedium!.wayaCopyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(ctx).colorScheme.primary600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildActionNav({
    required BuildContext context,
    required VoidCallback onTap,
    required Widget asset,
    required String text,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          asset,
          const Gap(4),
          Text(
            text,
            style: TextStyle().wayaCopyWith(
              color: color,
              fontFamily: WayaConstants.fontFamily,
              fontWeight: FontWeight.w400,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }
}
