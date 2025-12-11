import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/padding_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/waya_colors.dart';
import 'package:wayagram/core/theme/waya_textstyles.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/ugt/contest_details_view_tabs/ugt_details_contestants.dart';
import 'package:wayagram/features/ugt/contest_details_view_tabs/ugt_details_leaderboard.dart';
import 'package:wayagram/features/ugt/contest_details_view_tabs/ugt_post_all.dart';
import 'package:wayagram/features/ugt/vm/ugt_post_vm.dart';
import 'package:wayagram/features/ugt/vm/ugt_vm.dart';
import 'package:wayagram/features/ugt/vm/ugt_voters_contest_detail_vm.dart';
import 'package:wayagram/features/ugt/widgets/admin_card.dart';
import 'package:wayagram/features/ugt/widgets/contest_card.dart';
import 'package:wayagram/features/ugt/widgets/status_widget.dart';
import 'package:wayagram/shared/features/user/resource/user_resource.dart';
import 'package:wayagram/shared/share/share_gen_modal.dart';

class AdminContestDetails extends StatefulHookConsumerWidget {
  static const route = '/contest-details-page';
  final String id;
  const AdminContestDetails({required this.id, super.key});

  @override
  ConsumerState<AdminContestDetails> createState() =>
      _ManageContestDetailsState();
}

class _ManageContestDetailsState extends ConsumerState<AdminContestDetails> {
  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final dynamic args = ModalRoute.of(context)?.settings.arguments;
    final bool canViewDashboard = args != null
        ? args["canViewDashboard"] ?? false
        : false;

    var viewModelNotifier = ref.watch(votersContestNotifier.notifier);
    var model = ref.watch(selectedContestProvider.notifier).state;

    final String myPassedContestId = model?.id ?? "";
    final myContestId = useState(myPassedContestId);
    useEffect(() {
      ref
          .read(postProvider.notifier)
          .fetchSingleContest(contestId: myContestId.value, ref: ref);
      ref
          .read(votersContestNotifier.notifier)
          .getContestantProfileVoteDetails(myContestId.value);

      ref
          .read(votersContestNotifier.notifier)
          .fetchAllContestUnApprovedPosts(
            myContestId.value,
            hostApproved: false,
          );
      ref
          .read(votersContestNotifier.notifier)
          .fetchAllContestPosts(myContestId.value);

      ref
          .read(votersContestNotifier.notifier)
          .fetchAllContestApplicant(myContestId.value);
      ref
          .read(contestNotifierProvider.notifier)
          .updateContestViewCount(myContestId.value);

      return null;
    }, [myContestId.value]);
    var viewModel = ref.watch(votersContestNotifier);

    final selectedViewIndex = useState(0);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          if (WayaNav.canPop()) {
            WayaNav.goBack();
          }
        }
      },
      child: WayaScaffold(
        isLoading: false,
        isScrollable: true,
        onRefresh: () {
          ref
              .read(postProvider.notifier)
              .fetchSingleContest(contestId: myContestId.value, ref: ref);
          ref
              .read(votersContestNotifier.notifier)
              .getContestantProfileVoteDetails(myContestId.value);

          ref
              .read(votersContestNotifier.notifier)
              .fetchAllContestPosts(myContestId.value);
          return ref
              .read(votersContestNotifier.notifier)
              .fetchAllContestApplicant(myContestId.value);
        },
        title: "Contest Details",
        appBarTrailing: Row(
          children: [
            GestureDetector(
              onTap: () async {
                await WayaUtils.showModalSheet<ShareResult>(
                  WayaNav.context,
                  child: ShareGenModal(
                    link: WayaValueHelper.getShareableUrl(
                      WayaAppRoutes.getContestDetailRoute(myContestId.value),
                    ),
                  ),
                );
              },
              child: WayaAssets.icons.genSet.share.svg(fit: BoxFit.none),
            ),
            const Gap(20),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gap(10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      model?.title ?? "Title",
                      style: wayaTheme.textTheme.titleLarge,
                    ),
                    if (model?.status == "ACTIVE")
                      Container(
                        decoration: BoxDecoration(
                          color: Color(0xffE7F6EC), // Background color
                          borderRadius: BorderRadius.circular(
                            20,
                          ), // Rounded corners
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 1,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 8,
                              ),
                              child: Text(
                                "Live",
                                style: TextStyle(
                                  color: Color(0xff036B26),
                                  fontSize: 12.sp,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const Gap(15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    16,
                  ), // Adjust the radius as needed
                  child: model?.uploadCoverImages == null
                      ? Image.asset(
                          'assets/images/frameuni.png',
                          height: 200,
                          fit: BoxFit
                              .cover, // Ensures the image covers the area properly
                        )
                      : WayaImage(
                          imageUrl: model?.uploadCoverImages ?? "",
                          width: context.width,
                          height: 200,
                          fit: BoxFit
                              .cover, // Ensures the image covers the area properly
                        ),
                ),
                const Gap(15),
                Text(
                  "Contest Description",
                  style: wayaTheme.textTheme.bodyMedium,
                ),
                const Gap(5),
                Text(
                  model?.description ?? "Description",
                  style: WayaTextStyles.hintStyleBold.wayaCopyWith(
                    color: WayaColors.greyColor500,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const Gap(20),
                if (model?.contestStatus?.toLowerCase() == "rejected" ||
                    model?.contestStatus?.toLowerCase() == "Pending")
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      StatusWidget(
                        title: "Application",
                        content: model?.contestStatus ?? "",
                      ),
                      const Gap(10),
                      Text(
                        model?.contestStatus?.toLowerCase() == "rejected"
                            ? model?.rejectedReason ??
                                  "Contest rejected, Please goto Admin Dashboard to edit and resubmit"
                            : "Contest still in review by the Admin",
                        style: WayaTextStyles.hintStyleBold.wayaCopyWith(
                          color: WayaColors.greyColor500,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const Gap(10),
                    ],
                  ),

                if (model?.contestStatus?.toLowerCase() != "rejected" &&
                    model?.contestStatus?.toLowerCase() != "pending")
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UpcomingWidgetAdmin(
                            title: "Start Date",
                            content: formatDate(
                              model?.startDate ?? "2025-03-03T07:21:39.036Z",
                            ),
                          ),
                          const Gap(20),
                          UpcomingWidgetAdmin(
                            title: "End Date",
                            content: formatDate(
                              model?.endDate ?? "2025-03-03T07:21:39.036Z",
                            ),
                          ),
                          const Gap(20),
                          UpcomingWidgetAdmin(
                            title: "Entry Type",
                            content: model?.entryType ?? "",
                          ),
                          const Gap(20),
                          UpcomingWidgetAdmin(
                            title: "Duration",
                            content: getRealDateDiffBtwDate(
                              model?.startDate ?? "2025-03-03T07:21:39.036Z",
                              model?.endDate ?? "2025-03-03T07:21:39.036Z",
                            ),
                          ),
                        ],
                      ),
                      const Gap(10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UpcomingWidgetAdmin(
                            title: "Multiple Stages",
                            content: model?.multipleStages ?? "",
                          ),
                          const Gap(20),
                          UpcomingWidgetAdmin(
                            title: "Category",
                            content: model?.categoryName ?? "",
                          ),
                          const Gap(20),
                          UpcomingWidgetAdmin(
                            title: "Prize",
                            content: "${model?.winnerPrize}",
                          ),
                          const Gap(20),
                          UpcomingWidgetAdmin(
                            title: "Host",
                            isHost: true,
                            content: "",
                            userId: model?.profileId ?? "",
                          ),
                        ],
                      ),
                    ],
                  ),
                const Gap(20),
                if (viewModelNotifier.getLoggedInUserId() == model?.profileId ||
                    canViewDashboard)
                  WayaButton(
                    callback: () {
                      WayaNav.toNamed('/contest-mydashboard-profile-page');
                    },
                    color: wayaTheme.colorScheme.primary50,
                    text: "View Contest Dashboard",
                    textColor: wayaTheme.colorScheme.customPrimary,
                  ),
                if (viewModel.createPostId.trim().isNotEmpty)
                  WayaButton(
                    callback: () {
                      try {
                        ref.read(selectedContestProvider.notifier).state =
                            model;
                        WayaNav.toNamed(
                          '/contest-profile-page',
                          arguments: {
                            "id": viewModel.createPostProfileId.trim(),
                            "contest": model?.id ?? "",
                          },
                        );
                      } catch (e) {
                        debugPrint(e.toString());
                      }
                    },
                    color: wayaTheme.colorScheme.primary50,
                    text: "View Profile",
                    textColor: wayaTheme.colorScheme.customPrimary,
                  ),
                //? if user is not a host, has not registered for a contest, and not giving access to be a host
                //? and registration is open
                if (viewModelNotifier.getLoggedInUserId() != model?.profileId &&
                    // !canViewDashboard &&
                    viewModel.createPostId.trim().isEmpty &&
                    isTodayInRange(
                      model?.participationStartDate ?? "",
                      model?.participationEndDate ?? "",
                    ))
                  WayaButton(
                    callback: () {
                      try {
                        ref.read(selectedContestProvider.notifier).state =
                            model;

                        WayaNav.toNamed("/upcoming-contest-details");
                      } catch (e) {
                        debugPrint(e.toString());
                      }
                    },
                    color: wayaTheme.colorScheme.primary50,
                    text: "Contest Registration",
                    textColor: wayaTheme.colorScheme.customPrimary,
                  ),
                const Gap(15),
                Text(
                  "Top Contestants",
                  style: wayaTheme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Gap(15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (viewModel.myContestList.length >= 2)
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            ref.read(selectedContestantProfile.notifier).state =
                                viewModel.myContestList[1];
                            viewModelNotifier.updateContestId(model?.id);
                            ref.read(selectedContestProvider.notifier).state =
                                model;
                            WayaNav.toNamed(
                              '/contest-profile-page',
                              arguments: {
                                "id":
                                    viewModel.myContestList[1].profileId ?? "",
                                "contest": model?.id ?? "",
                              },
                            );
                          },
                          child: AdminCard(
                            imageUrl:
                                viewModel.myContestList[1].profilePhoto ??
                                "", // Change to your image path
                            rank: "2",
                            name:
                                viewModel
                                    .myContestList[1]
                                    .contestApplicant
                                    ?.fullName ??
                                "",
                            votes: "${viewModel.myContestList[1].votes} Votes",
                          ),
                        ),
                      ),
                    if (viewModel.myContestList.isNotEmpty)
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            ref.read(selectedContestantProfile.notifier).state =
                                viewModel.myContestList[0];
                            ref.read(selectedContestProvider.notifier).state =
                                model;
                            WayaNav.toNamed(
                              '/contest-profile-page',
                              arguments: {
                                "id":
                                    viewModel.myContestList[0].profileId ?? "",
                                "contest": model?.id ?? "",
                              },
                            );
                          },
                          child: AdminCard(
                            imageUrl:
                                viewModel.myContestList[0].profilePhoto ??
                                "", // Change to your image path
                            rank: "1",
                            isCenter: true,
                            radius: 40,
                            name:
                                viewModel
                                    .myContestList[0]
                                    .contestApplicant
                                    ?.fullName ??
                                "",
                            votes: "${viewModel.myContestList[0].votes} Votes",
                          ),
                        ),
                      ),
                    if (viewModel.myContestList.length >= 3)
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            ref.read(selectedContestantProfile.notifier).state =
                                viewModel.myContestList[2];
                            ref.read(selectedContestProvider.notifier).state =
                                model;
                            WayaNav.toNamed(
                              '/contest-profile-page',
                              arguments: {
                                "id":
                                    viewModel.myContestList[2].profileId ?? "",
                                "contest": model?.id ?? "",
                              },
                            );
                          },
                          child: AdminCard(
                            imageUrl:
                                viewModel.myContestList[2].profilePhoto ?? "",
                            rank: "3",
                            name:
                                viewModel
                                    .myContestList[2]
                                    .contestApplicant
                                    ?.fullName ??
                                "",
                            votes: "${viewModel.myContestList[2].votes} Votes",
                          ),
                        ),
                      ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    WayaTabButton(
                      isSelected: selectedViewIndex.value == 0,
                      isLongerTab: true,
                      text: 'Posts',
                      onTap: () => selectedViewIndex.value = 0,
                    ),
                    WayaTabButton(
                      isSelected: selectedViewIndex.value == 1,
                      isLongerTab: true,
                      text: 'Leaderboard',
                      onTap: () => selectedViewIndex.value = 1,
                    ),
                    WayaTabButton(
                      isSelected: selectedViewIndex.value == 2,
                      isLongerTab: true,
                      text: 'Contestants',
                      onTap: () => selectedViewIndex.value = 2,
                    ),
                  ],
                ),
                const Gap(10),
                if (selectedViewIndex.value == 0)
                  UgtPostAllContestant(
                    model,
                    canViewDashboard: canViewDashboard,
                  ),
                if (selectedViewIndex.value == 1) UgtDetailsLeaderboard(model),
                if (selectedViewIndex.value == 2) UgtDetailsContestants(model),
                //  if (selectedViewIndex.value == 3) UgtDetailsGallery(model),
              ],
            ),
          ),
        ),
        floatingActionButton: viewModel.createPostId.trim().isNotEmpty
            ? SizedBox(
                height: 50,
                width: 50,
                child: WayaButton(
                  callback: () {
                    viewModelNotifier.updateContestId(model?.id);
                    WayaNav.toNamed('/create-contest-post');
                  },
                  height: 50,
                  centerWidget: Center(
                    child: Icon(
                      Icons.add,
                      color: wayaTheme.colorScheme.white,
                      size: 40,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Color getColor(bool isText, String text) {
    return isText ? Color(0xff9E0A05) : Color(0xffFEF6E7);
    /*  } else if (text == "rejected") {
      return isText ? Color(0xff9E0A05) : Color(0xffFBEAE9);
    } else {
      return isText ? Color(0xff865503) : Color(0xffFEF6E7);
    } */
  }
}

class UpcomingWidgetAdmin extends StatelessWidget {
  final String title;
  final String content;
  final bool status;
  final String userId;
  final bool isHost;
  final bool isFromDetailsPage;
  const UpcomingWidgetAdmin({
    super.key,
    required this.title,
    required this.content,
    this.status = false,
    this.isHost = false,
    this.userId = "",
    this.isFromDetailsPage = false,
  });

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: context.width * 0.18,
          child: Text(
            title,
            style: WayaTextStyles.bodySmall.wayaCopyWith(
              color: WayaColors.greyColor500,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const Gap(5),
        if (!status)
          SizedBox(
            width: context.width * 0.19,
            child: Text(
              content,
              // overflow: TextOverflow.ellipsis,
              style: wayaTheme.textTheme.bodySmall!.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        if (status)
          Container(
            decoration: BoxDecoration(
              color: getColor(false, content.toLowerCase()), // Background color
              borderRadius: BorderRadius.circular(20), // Rounded corners
            ),
            child: isHost
                ? WayaFutureSubscriber(
                    future: UserResource.getUserDetails(userId),
                    suspense: (context) => const SizedBox(),
                    builder: (context, data) => data == null
                        ? const SizedBox()
                        : Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 8,
                            ),
                            child: Text(
                              data.$1.fullname,
                              style: TextStyle(
                                color: getColor(true, content.toLowerCase()),
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                  )
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 8,
                      ),
                      child: Text(
                        content,
                        style: WayaTextStyles.bodySmall.copyWith(
                          color: getColor(true, content.toLowerCase()),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
          ),
      ],
    );
  }

  Color getColor(bool isText, String text) {
    if (text == "pending") {
      return isText ? Color(0xff865503) : Color(0xffFEF6E7);
    } else if (text == "rejected") {
      return isText ? Color(0xff9E0A05) : Color(0xffFBEAE9);
    } else {
      return isText ? Color(0xff036B26) : Color(0xffE7F6EC);
    }
  }
}
