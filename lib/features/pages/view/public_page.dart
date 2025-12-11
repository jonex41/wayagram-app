import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:svg_flutter/svg_flutter.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/pages/state/page_state.dart';
import 'package:wayagram/features/pages/view/edit_page_info.dart';
import 'package:wayagram/features/pages/view/page_approval_screen.dart';
import 'package:wayagram/features/pages/view/page_post.dart';
import 'package:wayagram/features/pages/view/team_page.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/features/promotion/data/models/promotion_service_type.dart';
import 'package:wayagram/features/promotion/views/promote.dart';
import 'package:wayagram/features/promotion/vm/create_promotion_vm.dart';
import 'private_page.dart';
import 'report_page.dart';
import 'package:wayagram/shared/cache/page.dart';
import 'package:wayagram/shared/features/pages/notifier/page_notifier.dart';
import 'package:wayagram/shared/features/profile/model/pages.dart';

class PublicPage extends ConsumerStatefulWidget {
  static const route = '/pages/public';
  final String id;

  const PublicPage({super.key, required this.id});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PublicPageState();
}

class _PublicPageState extends ConsumerState<PublicPage>
    with SingleTickerProviderStateMixin {
  final handler = WayaObservableScrollController();
  final loadingController = ValueNotifier(false);
  PageModel? _thisPage;
  int _selectedIndex = 0;

  Future<void> _followPage() async {
    final notifier = ref.read(pageNotifierProvider.notifier);

    //? Then leave the page.
    if (notifier.isMemberOf(widget.id)) {
      await notifier.unfollowPage(widget.id);
    } else {
      await notifier.followPage(widget.id);
    }
    setState(() {});
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      print("Hello i am here 222");
      ref.read(pageVmProvider.notifier).getPageMember(widget.id);
      ref.read(pageVmProvider.notifier).getJoinRequest(widget.id);
      ref.read(pageVmProvider.notifier).updatePageViewCount(widget.id);
      final notifier = ref.watch(pageVmProvider.notifier);
      // print("i am here 1");
      //  if (wayaPageCache.getCachedData(widget.id) != null) return;
      // print("i am here 2");
      final result = await ref
          .read(pageNotifierProvider.notifier)
          .getSinglePage(widget.id);
      //  print("Hello $result");
      setState(() {
        //  print("Hello ${result?.toJson()}");
        notifier.updateAdminCanCreate(result?.adminsCanCreate ?? false);
        _thisPage = result;
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final state = ref.watch(pageVmProvider);

    final followers = state.pageFollowerDocs ?? [];

    //? Return this component.
    final page = wayaPageCache.getCachedData(widget.id) ?? _thisPage;
    print(page?.toJson());

    //? If this is not found.
    if (page == null) {
      return const ColoredBox(color: Colors.white);
    }

    //? Fetch the data of this page.
    if (page.ownerId == ConversationState.self.id ||
        followers
                .where(
                  (follower) =>
                      follower.followerId == ConversationState.self.id,
                )
                .firstOrNull !=
            null) {
      return PrivatePage(page: page);
    }

    //? Return the Scaffolded screen here.
    return WayaScaffold(
      padding: EdgeInsets.zero,
      isLoading: false,
      isScrollable: false,
      appBarTrailing: Row(
        spacing: 12,
        children: [
          InkWell(
            onTap: () {
              WayaNav.toNamed(
                '/searchGroupAndPage',
                arguments: {'pageId': widget.id, 'name': 'page'},
              );
            },
            child: WayaAssets.icons.genSet.search.svg(fit: BoxFit.none),
          ),
          InkWell(
            onTap: () => SharePlus.instance.share(
              ShareParams(
                text: WayaValueHelper.getShareableUrl(
                  WayaAppRoutes.getPageDetailsPage(widget.id),
                ),
                subject: 'Share ${page.name}',
              ),
            ),
            child: WayaAssets.icons.genSet.share.svg(fit: BoxFit.none),
          ),
          PopupMenuButton(
            onSelected: (value) {},
            iconColor: wayaTheme.colorScheme.greyColor400,
            position: PopupMenuPosition.under,
            itemBuilder: (context) {
              return [
                if (page.ownerId == ConversationState.self.id)
                  PopupMenuItem<int>(
                    value: 0,
                    onTap: () {
                       ref.invalidate(promotionVmProvider);
                      WayaNav.toNamed(
                        Promote.route,
                        arguments: {
                          "contentId": page.id,
                          "contentType": PromotionServiceType.page.name,
                          "data": page,
                        },
                      );
                    },
                    child: WayaActionNav(
                      context: context,
                      asset: SvgPicture.asset(
                        WayaAssets.icons.mFire.path,
                        height: 20,
                      ),
                      text: "Promote Page",
                      color: wayaTheme.colorScheme.customBlack,
                    ),
                  ),
                if (page.ownerId != ConversationState.self.id)
                  PopupMenuItem<int>(
                    value: 0,
                    onTap: () {
                      WayaUtils.showModalSheet(
                        context,
                        child: ReportPage(
                          statuses: ["Issues", "Bad"],
                          currentStatus: "",
                          pageId: page.id,
                        ),
                      );
                    },
                    child: WayaActionNav(
                      context: context,
                      asset: SvgPicture.asset(
                        WayaAssets.icons.sRepostDone.path,
                        height: 20,
                      ),
                      text: "Report Page",
                      color: wayaTheme.colorScheme.customBlack,
                    ),
                  ),
                PopupMenuItem<int>(
                  value: 1,
                  onTap: () => SharePlus.instance.share(
                    ShareParams(
                      text: WayaValueHelper.getShareableUrl(
                        WayaAppRoutes.getPageDetailsPage(widget.id),
                      ),
                      subject: 'Share ${page.name}',
                    ),
                  ),
                  child: WayaActionNav(
                    context: context,
                    asset: WayaAssets.icons.genSet.share.svg(fit: BoxFit.none),
                    text: "  Share Page link",
                    color: wayaTheme.colorScheme.customBlack,
                  ),
                ),
                // PopupMenuItem<int>(
                //   value: 2,
                //   onTap: () async {
                //     WayaUtils.showModalSheet(
                //       context,
                //       child: ReportPage(
                //         statuses: pageReport,
                //         currentStatus: "",
                //         pageId: widget.id,
                //       ),
                //     );
                //   },
                //   child: WayaActionNav(
                //     context: context,
                //     asset: SvgPicture.asset('assets/images/pages/flag.svg'),
                //     text: "  Report Page",
                //     color: wayaTheme.colorScheme.customBlack,
                //   ),
                // ),
              ];
            },
            child: WayaAssets.icons.genSet.moreHorz.svg(fit: BoxFit.none),
          ),
          const Gap(8),
        ],
      ),
      body: WayaObservableScrollView(
        handler: handler,
        shouldFetch: !state.isLoading,
        isAtEnd: !state.hasMorePosts,
        scrollNotice: 120,
        onReachEnd: () async =>
            await ref.read(pageVmProvider.notifier).getPagePosts(widget.id),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    //? This is fine.
                    Container(
                      width: double.infinity,
                      height: 200, // Banner height
                      decoration: BoxDecoration(
                        color: WayaColors.primaryBrown50,
                        borderRadius: BorderRadius.circular(0),
                        image: page.coverImage != null
                            ? DecorationImage(
                                image: SafeImageUtils.safeNetworkImage(
                                  page.coverImage ?? "",
                                )!,
                                fit: BoxFit.cover,
                              )
                            : DecorationImage(
                                image: AssetImage(
                                  WayaAssets.images.pages.imagePlaceholder.path,
                                ),
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),

                    // Some there.
                    Gap(15.h),

                    //? This is fine.
                    if (!state.isAdmin &&
                        (_thisPage != null &&
                            ConversationState.self.id != _thisPage!.ownerId))
                      Visibility(
                        visible:
                            page.isPublic == true ||
                            ref
                                .read(pageNotifierProvider.notifier)
                                .isMemberOf(widget.id),
                        maintainState: true,
                        maintainAnimation: true,
                        maintainSize: true,
                        child: GestureDetector(
                          onTap: _followPage,
                          child: Container(
                            margin: EdgeInsets.only(right: 20.w),
                            padding: EdgeInsets.symmetric(
                              vertical: 5.h,
                              horizontal: 8.w,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: wayaTheme.colorScheme.primary600,
                                width: 1.5,
                              ),
                              color: wayaTheme.colorScheme.white,
                              borderRadius: BorderRadius.circular(7.r),
                            ),
                            child: Text(
                              ref
                                      .read(pageNotifierProvider.notifier)
                                      .isMemberOf(widget.id)
                                  ? "Following"
                                  : "Follow",
                              style: wayaTheme.textTheme.labelSmall
                                  ?.wayaCopyWith(
                                    color: wayaTheme.colorScheme.primary600,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    if (state.isAdmin ||
                        (_thisPage != null &&
                            ConversationState.self.id == _thisPage!.ownerId))
                      GestureDetector(
                        onTap: () async {
                          final result = await WayaNav.to(
                            transition: WayaTransition.circularReveal,
                            duration: const Duration(milliseconds: 500),
                            EditPageInfo(page: page),
                          );
                          setState(() {});
                          //? If this is fine.
                          if (result != null) return;
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 20.w),
                          padding: EdgeInsets.all(5.0),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: wayaTheme.colorScheme.primary600,
                              width: 1.5,
                            ),
                            color: wayaTheme.colorScheme.white,
                            borderRadius: BorderRadius.circular(7.r),
                          ),
                          child: Text(
                            'Edit Page Info',
                            style: wayaTheme.textTheme.labelSmall?.wayaCopyWith(
                              color: wayaTheme.colorScheme.primary600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                //? This is fine.
                Positioned(
                  left: 16.w,
                  top: 170.h,
                  child: WayaDp(
                    radius: 30.r,
                    image: page.profileImage,
                    isSelf: false,
                    isEdit: false,
                  ),
                ),
              ],
            ),

            //? This section.
            Padding(
              padding: const EdgeInsets.only(left: 15, right: 15, bottom: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  //? First the name.
                  Text(page.name, style: wayaTheme.textTheme.bodyMedium),
                  Text(
                    page.description,
                    style: wayaTheme.textTheme.bodyMedium!.wayaCopyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: wayaTheme.colorScheme.greyColor500,
                    ),
                  ),
                  const Gap(10),
                  Row(
                    children: [
                      //? This is fine too.
                      InkWell(
                        onTap: () => WayaNav.toNamed(
                          '/pageFollowerScreen',
                          arguments: {'pageId': widget.id},
                        ),
                        child: actionType2(
                          WayaValueHelper.formatNumber(page.followerCount),
                          'Followers',
                        ),
                      ),

                      //? Some space.
                      const Gap(10),

                      //? Now here we are.
                      actionType2(
                        WayaValueHelper.formatNumber(state.postCount ?? 0),
                        'Posts',
                      ),
                    ],
                  ),

                  // Some space.
                  const Gap(10),
                ],
              ),
            ),

            ///
            //? When the user is a member of this group.
            if (ref.read(pageNotifierProvider.notifier).isMemberOf(widget.id) ||
                page.isPublic == true) ...[
              //? Our tab bar.
              Row(
                children: [
                  WayaTabButton(
                    isSelected: _selectedIndex == 0,
                    text: 'Posts',
                    onTap: () => setState(() => _selectedIndex = 0),
                  ),
                  WayaTabButton(
                    isSelected: _selectedIndex == 1,
                    text: 'Team',
                    onTap: () => setState(() => _selectedIndex = 1),
                  ),

                  if (page.ownerId == ConversationState.self.id ||
                      state.isAdmin)
                    WayaTabButton(
                      isSelected: _selectedIndex == 2,
                      text: 'Approval',
                      onTap: () => setState(() => _selectedIndex = 2),
                    ),
                ],
              ),

              // Some space.
              Gap(15.h),

              //? Selected content.
              if (_selectedIndex == 0)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.w),
                  child: PagePost(pageId: widget.id),
                )
              else if (_selectedIndex == 1)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.w),
                  child: TeamPage(pageId: widget.id, page: page),
                )
              else if (_selectedIndex == 2 &&
                  (page.ownerId == ConversationState.self.id || state.isAdmin))
                PageApprovalScreen(pageId: page.id),
            ] else ...[
              Gap(100.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    WayaAssets.icons.genSet.lock.svg(),
                    Gap(10.h),
                    Text(
                      'This page is private',
                      style: wayaTheme.textTheme.titleLarge,
                    ),
                    Gap(10.h),
                    Text(
                      'You must join to see posts and participate',
                      style: wayaTheme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w400,
                        fontFamily: WayaConstants.fontFamily,
                        fontSize: 16.sp,
                      ),
                    ),
                    Gap(30.h),
                    WayaProgressiveButton(
                      notifier: loadingController,
                      callback: () async => ref
                          .read(pageNotifierProvider.notifier)
                          .followPage(widget.id),
                      text: 'Join & Request Access',
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton:
          ref.read(pageNotifierProvider.notifier).isMemberOf(widget.id) ||
              page.ownerId == ConversationState.self.id && !state.isAdmin
          ? SizedBox(
              height: 50,
              width: 50,
              child: WayaButton(
                callback: () =>
                    WayaNav.toNamed(WayaAppRoutes.getPagePostScreen(page.id)),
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
          : state.isAdmin && state.adminCanCreate
          ? SizedBox(
              height: 50,
              width: 50,
              child: WayaButton(
                callback: () =>
                    WayaNav.toNamed(WayaAppRoutes.getPagePostScreen(page.id)),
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
    );
  }

  Widget actionType2(String txt, String txt2, {Function()? onPressed}) {
    final wayaTheme = Theme.of(context);
    return InkWell(
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      onTap: onPressed,
      child: Row(
        children: [
          Text(txt, style: wayaTheme.textTheme.bodySmall),
          const Gap(3),
          Text(
            txt2,
            style: wayaTheme.textTheme.bodyMedium!.wayaCopyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: wayaTheme.colorScheme.greyColor500,
            ),
          ),
        ],
      ),
    );
  }
}
