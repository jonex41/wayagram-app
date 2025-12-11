import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/group/view/report_group_post.dart';
import 'package:wayagram/features/pages/state/page_state.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/features/post/view/comment.dart';
import 'package:wayagram/features/promotion/data/models/promotion_service_type.dart';
import 'package:wayagram/features/promotion/views/promote.dart';
import 'package:wayagram/features/promotion/vm/create_promotion_vm.dart';
import 'package:wayagram/shared/cache/post.dart';
import 'package:wayagram/shared/engagement/provider/post_engagement_monitor.dart';
import 'package:wayagram/shared/engagement/provider/services_provider.dart';
import 'package:wayagram/shared/features/media/video.dart';
import 'package:wayagram/shared/features/profile/logic/default.dart';
import 'package:wayagram/shared/features/profile/model/post.dart';
import 'package:wayagram/shared/features/profile/vm/post_notifier.dart';
import 'package:wayagram/shared/features/profile/widget/action_type.dart';
import 'package:wayagram/shared/features/user/models/user_details_model.dart';
import 'package:wayagram/shared/features/user/resource/user_resource.dart';
import 'package:wayagram/shared/features/user/widget/profile_picture.dart';

class WayaPostWidget extends StatefulWidget {
  final PostModel data;
  final PostModel? repostPostModeldata;
  final int index;
  final bool padded;
  final String? sourceType;

  final String? reposterUserId;

  const WayaPostWidget({
    super.key,
    required this.data,
    required this.index,
    this.sourceType,
    this.repostPostModeldata,
    this.reposterUserId,
    this.padded = false,
  });

  @override
  State<WayaPostWidget> createState() => _WayaPostWidgetState();
}

class _WayaPostWidgetState extends State<WayaPostWidget> {
  final pageController = PageController(initialPage: 0);
  late final List<WayaVideoController> videoControllers;

  @override
  void initState() {
    super.initState();
   
    videoControllers = List.generate(
      widget.data.media.length,
      (index) => WayaVideoController(),
    );
  }

  @override
  void dispose() {
    for (final controller in videoControllers) {
      controller.dispose();
    }
    pageController.dispose();
    super.dispose();
  }

  void showComments(BuildContext context) async {
    final result = await WayaNav.to(
      transition: WayaTransition.downToUp,
      PostCommentsWidget(id: widget.data.id, post: widget.data),
    );

    //? Do nothing.
    if (result == null) return;
  }

  void _sharePost(
    PostEngagementMonitor engagementMonitor,
    serviceNotifier,
    WidgetRef ref,
  ) async {
    //? Acknowledge this user's choice to share the post.
    postEngagement(engagementMonitor, widget.data, PostPoints.sharePoint.value);

    //? Share the post.
    final _ = await WayaNavigationHelper.sharePost(
     widget.data,
      ref,
       widget.repostPostModeldata
    );
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final screenSize = MediaQuery.sizeOf(context);

    //? Listening to the consumer here might have the downside of every post
    //? that is spawned using this listening for state changes by itself. Might
    //? present scaling issues in the future but that is left to be seen.
    final postBody = ValueListenableBuilder(
      valueListenable: wayaPostCache,
      builder: (context, redraws, _) {
        final postData = wayaPostCache.getCachedData(widget.data.id);

        //? Hide this away when it is deleted.
        if (postData == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 30),
            child: const Text("This Post has been deleted"),
          );
        }
        //? If there is anything to show...
        return Center(
          child: Consumer(
            builder: (context, ref, _) {
              print("i am here now click");
              //? Obtain any references to a component we need here.
              final bookmarksState = ref.watch(userSavedPostsProvider);
              final bookmarkNotifier = ref.read(
                userSavedPostsProvider.notifier,
              );
              final engagementMonitor = ref.read(
                postEngagementProvider.notifier,
              );
              final serviceNotifier = ref.read(servicesProvider.notifier);
              final pageNotifier = ref.read(pageVmProvider.notifier);
              // (UserDetailsModel, SocialProfileModel)? user = null;
              // UserResource.getUserDetails(widget.data.userId).then((e) {
              //   user = e;
              // });

              //? Send the real widget forward.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  //? First, some space here for good measure.
                  if (widget.index != 0) SizedBox(height: 15.h),

                  //? The post itself.
                  Padding(
                    padding: widget.padded
                        ? EdgeInsets.fromLTRB(15.0.w, 25.h, 15.w, 15.h)
                        : EdgeInsets.zero,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The user's profile location
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (postData.group != null)
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  WayaNav.toNamed(
                                    WayaAppRoutes.getGroupDetailsPage(
                                      postData.groupId ?? '',
                                    ),
                                  );
                                },
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    //? The user's image.
                                    // if (widget.data.user != null)
                                    //   ChatProfilePicture(
                                    //     user: widget.data.user,
                                    //     radius: 20.h,
                                    //     showActive: false,
                                    //   ),
                                    //
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: InkWell(
                                        onTap: () => WayaNav.toNamed(
                                          WayaAppRoutes.getProfileRoute(
                                            postData.user?.id ?? "",
                                            'profile',
                                          ),
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                        splashColor: wayaTheme
                                            .colorScheme
                                            .primary
                                            .withAlpha(30),
                                        focusColor: const Color.fromARGB(
                                          255,
                                          179,
                                          173,
                                          170,
                                        ).withAlpha(30),
                                        highlightColor: wayaTheme
                                            .colorScheme
                                            .primary
                                            .withAlpha(30),
                                        child: Card(
                                          elevation: 0,
                                          color: Colors.transparent,
                                          child: Container(
                                            padding: const EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              bottom: 15,
                                            ),
                                            decoration: BoxDecoration(
                                              // color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    ChatProfilePicture(
                                                      user: postData.user,
                                                      radius: 20.h,
                                                      showActive: false,
                                                    ),
                                                    Gap(10),
                                                    Column(
                                                      // mainAxisAlignment: MainAxisAlignment.start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      spacing: 3,
                                                      children: [
                                                        //* The user's name.
                                                        Text(
                                                          postData
                                                                  ?.user
                                                                  ?.fullname ??
                                                              '',
                                                          style: wayaTheme
                                                              .textTheme
                                                              .bodyBold
                                                              .copyWith(
                                                                fontSize: 16.sp,
                                                              ),
                                                        ),

                                                        //* When the user joined
                                                        Text(
                                                          WayaDateHelper.getSocialTimeAgo(
                                                            postData.createdAt,
                                                          ),
                                                          style: wayaTheme
                                                              .textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                                fontSize: 14.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                color: wayaTheme
                                                                    .colorScheme
                                                                    .greyColor500,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    //
                                    // WayaFutureSubscriber(
                                    //   future: UserResource.getUserDetails(
                                    //     widget.data.userId,
                                    //   ),
                                    //   suspense: (context) => const SizedBox(),
                                    //   builder: (context, data) => data == null
                                    //       ? const SizedBox()
                                    //       : ),

                                    // WayaDp(
                                    //   image:
                                    //       postData.group?.profileImage ??
                                    //       postData.group?.coverImage,
                                    //   isSelf: false,
                                    //   radius: 20,
                                    // ),

                                    // Space.
                                    SizedBox(width: 10.w),

                                    //? The user's name and configuration information.
                                    //  if (widget.data.user != null)  Column(
                                    //     // mainAxisAlignment: MainAxisAlignment.start,
                                    //     crossAxisAlignment:
                                    //         CrossAxisAlignment.start,
                                    //     spacing: 3,
                                    //     children: [
                                    //       //* The user's name.
                                    //       Text(
                                    //         widget.data.user?.fullname ?? '',
                                    //         style: wayaTheme.textTheme.bodyBold
                                    //             .copyWith(fontSize: 16.sp),
                                    //       ),

                                    //       //* When the user joined
                                    //       Text(
                                    //         WayaDateHelper.getSocialTimeAgo(
                                    //           postData.createdAt,
                                    //         ),
                                    //         style: wayaTheme.textTheme.bodyMedium
                                    //             ?.copyWith(
                                    //               fontSize: 14.sp,
                                    //               fontWeight: FontWeight.w400,
                                    //               color: wayaTheme
                                    //                   .colorScheme
                                    //                   .greyColor500,
                                    //             ),
                                    //       ),
                                    //     ],
                                    //   ),
                                  ],
                                ),
                              )
                            else if (postData.page != null)
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  WayaNav.toNamed(
                                    WayaAppRoutes.getPageDetailsPage(
                                      postData.pageId ?? '',
                                    ),
                                  );
                                },
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    //? The user's image.
                                    // WayaDp(
                                    //   image:
                                    //       postData.page?.profileImage ??
                                    //       postData.page?.coverImage,
                                    //   isSelf: false,
                                    //   radius: 20,
                                    // ),
                                    //here
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: InkWell(
                                        onTap: () => WayaNav.toNamed(
                                          WayaAppRoutes.getProfileRoute(
                                            postData.user?.id ?? "",
                                            'profile',
                                          ),
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                        splashColor: wayaTheme
                                            .colorScheme
                                            .primary
                                            .withAlpha(30),
                                        focusColor: const Color.fromARGB(
                                          255,
                                          179,
                                          173,
                                          170,
                                        ).withAlpha(30),
                                        highlightColor: wayaTheme
                                            .colorScheme
                                            .primary
                                            .withAlpha(30),
                                        child: Card(
                                          elevation: 0,
                                          color: Colors.transparent,
                                          child: Container(
                                            padding: const EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              bottom: 15,
                                            ),
                                            decoration: BoxDecoration(
                                              //color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    ChatProfilePicture(
                                                      user: postData.user,
                                                      radius: 20.h,
                                                      showActive: false,
                                                    ),
                                                    Gap(10),
                                                    Column(
                                                      // mainAxisAlignment: MainAxisAlignment.start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      spacing: 3,
                                                      children: [
                                                        //* The user's name.
                                                        Text(
                                                          postData
                                                                  ?.user
                                                                  ?.fullname ??
                                                              '',
                                                          style: wayaTheme
                                                              .textTheme
                                                              .bodyBold
                                                              .copyWith(
                                                                fontSize: 16.sp,
                                                              ),
                                                        ),

                                                        //* When the user joined
                                                        Text(
                                                          formatTimeAgo(
                                                            '${postData.createdAt}',
                                                          ),
                                                          style: wayaTheme
                                                              .textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                                fontSize: 14.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                color: wayaTheme
                                                                    .colorScheme
                                                                    .greyColor500,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    //here
                                    // WayaFutureSubscriber(
                                    //   future: UserResource.getUserDetails(
                                    //     widget.data.userId,
                                    //   ),
                                    //   suspense: (context) => const SizedBox(),
                                    //   builder: (context, data) => data == null
                                    //       ? const SizedBox()
                                    //       :  ),

                                    // Space.
                                    // SizedBox(width: 10.w),

                                    // //? The user's name and configuration information.
                                    // Column(
                                    //   // mainAxisAlignment: MainAxisAlignment.start,
                                    //   crossAxisAlignment:
                                    //       CrossAxisAlignment.start,
                                    //   spacing: 3,
                                    //   children: [
                                    //     //* The user's name.
                                    //     Text(
                                    //       postData.page?.name ?? '',
                                    //       style: wayaTheme.textTheme.bodyBold
                                    //           .copyWith(fontSize: 16.sp),
                                    //     ),

                                    //     //* When the user joined
                                    //     Text(
                                    //       formatTimeAgo(
                                    //         '${postData.createdAt}',
                                    //       ),
                                    //       style: wayaTheme.textTheme.bodyMedium
                                    //           ?.copyWith(
                                    //             fontSize: 14.sp,
                                    //             fontWeight: FontWeight.w400,
                                    //             color: wayaTheme
                                    //                 .colorScheme
                                    //                 .greyColor500,
                                    //           ),
                                    //     ),
                                    //   ],
                                    // ),
                                  ],
                                ),
                              )
                            else
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => WayaNav.toNamed(
                                  WayaAppRoutes.getProfileRoute(
                                    postData.userId,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    //? The user's image.
                                    // ChatProfilePicture(
                                    //   user: postData.user!,
                                    //   radius: 20,
                                    //   showActive: false,
                                    // ),

                                    // Space.
                                    SizedBox(width: 10.w),

                                    //? The user's name and configuration information.
                                    Column(
                                      // mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 3,
                                      children: [
                                        //* The user's name.
                                        Text(
                                          postData.user?.fullname ?? '',
                                          style: wayaTheme.textTheme.bodyBold
                                              .copyWith(fontSize: 16.sp),
                                        ),

                                        //* When the user joined
                                        Text(
                                          formatTimeAgo(
                                            '${postData.createdAt}',
                                          ),
                                          style: wayaTheme.textTheme.bodyMedium
                                              ?.copyWith(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w400,
                                                color: wayaTheme
                                                    .colorScheme
                                                    .greyColor500,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                            // Space
                            const Spacer(),

                            //? Repost
                            PopupMenuButton(
                              onSelected: (value) {},
                              position: PopupMenuPosition.under,
                              itemBuilder: (context) {
                                return [
                                  //? First, the button to share a post.
                                  PopupMenuItem<int>(
                                    value: 2,
                                    onTap: () {
                                      // print("i am here now");
                                      _sharePost(
                                        engagementMonitor,
                                        serviceNotifier,
                                        ref,
                                      );
                                    },
                                    child: WayaActionNav(
                                      context: context,
                                      asset: WayaAssets.icons.share.svg(
                                        height: 20,
                                      ),
                                      text: "Share Post",
                                      color: wayaTheme.colorScheme.customBlack,
                                    ),
                                  ),

                                  // repost edit
                                  if (widget.sourceType == "repost" &&
                                      widget.reposterUserId ==
                                          ConversationState.self.id)
                                    PopupMenuItem<int>(
                                      value: 3,
                                      onTap: () {
                                        _sharePost(
                                          engagementMonitor,
                                          serviceNotifier,
                                          ref,
                                        );
                                      },
                                      child: WayaActionNav(
                                        context: context,
                                        asset: WayaAssets.images.pages.delete
                                            .svg(
                                              colorFilter: ColorFilter.mode(
                                                wayaTheme.colorScheme.error500,
                                                BlendMode.srcIn,
                                              ),
                                              height: 20,
                                            ),
                                        text: "Edit Repost",
                                        color: wayaTheme.colorScheme.error500,
                                      ),
                                    ),

                                  //? Controls that only show if this is the creator of the post.
                                  if (postData.userId ==
                                      ConversationState.self.id) ...[
                                    //? Second, the button to delete a post
                                    PopupMenuItem<int>(
                                      value: 1,
                                      onTap: () => pageNotifier.deletePost(
                                        context,
                                        postId: postData.id,
                                        userId: ConversationState.self.id,
                                      ),
                                      child: WayaActionNav(
                                        context: context,
                                        asset: WayaAssets.images.pages.delete
                                            .svg(
                                              colorFilter: ColorFilter.mode(
                                                wayaTheme.colorScheme.error500,
                                                BlendMode.srcIn,
                                              ),
                                              height: 20,
                                            ),
                                        text: "Delete Post",
                                        color: wayaTheme.colorScheme.error500,
                                      ),
                                    ),
                                    if (widget.sourceType != 'repost')
                                      PopupMenuItem<int>(
                                        value: 4,
                                        onTap: () {
                                          WayaNav.toNamed(
                                            WayaAppRoutes.getEditPostScreen(
                                              postData.id,
                                              postData.content,
                                              postData.privacy ?? '  ',
                                              postData.media.isEmpty
                                                  ? ''
                                                  : jsonEncode(postData.media),
                                            ),
                                          );
                                        },
                                        child: WayaActionNav(
                                          context: context,
                                          asset: WayaAssets.images.pages.editor
                                              .image(
                                                color: wayaTheme
                                                    .colorScheme
                                                    .greyColor600,
                                                height: 20,
                                              ),
                                          text: "Edit Post",
                                          color: wayaTheme
                                              .colorScheme
                                              .greyColor600,
                                        ),
                                      ),

                                    PopupMenuItem<int>(
                                      value: 3,
                                      onTap: () async {
                                        ref.invalidate(promotionVmProvider);
                                        //postData.id;
                                        WayaNav.toNamed(
                                          Promote.route,
                                          arguments: {
                                            "contentId": widget.data.id,
                                            "contentType":
                                                PromotionServiceType.post.name,
                                            "data": '',
                                          },
                                        );
                                      },
                                      child: WayaActionNav(
                                        context: context,
                                        asset: WayaAssets.icons.mFire.svg(
                                          height: 20,
                                        ),
                                        text: "Promote Post",
                                        color:
                                            wayaTheme.colorScheme.customBlack,
                                      ),
                                    ),
                                  ]
                                  //? Buttons that show when this is not the author of
                                  //? the post.
                                  else ...[
                                    //? Third, the button to report a group post.
                                    PopupMenuItem<int>(
                                      value: 0,
                                      onTap: () {
                                        WayaUtils.showModalSheet(
                                          context,
                                          child: ReportGroupPost(
                                            statuses: pageReport,
                                            currentStatus: "",
                                            postId: postData.id,
                                          ),
                                        );
                                      },
                                      child: WayaActionNav(
                                        context: context,
                                        asset: WayaAssets.images.pages.flag
                                            .svg(),
                                        text: "Report",
                                        color:
                                            wayaTheme.colorScheme.customBlack,
                                      ),
                                    ),
                                  ],
                                ];
                              },
                              child: WayaAssets.images.polls.menu.image(
                                height: 32.h,
                              ),
                            ),
                          ],
                        ),

                        // Some space.
                        if (postData.content != null) SizedBox(height: 15.h),

                        //? For the post description.
                        WayaCollapsibleText(
                          postData.content != null
                              ? removeHashtags(
                                  '${postData.content}'.capitalizeFirst,
                                )
                              : "",
                          maxLines: 2,
                          fontSize: 14.sp,
                          style: wayaTheme.textTheme.bodyMedium!.copyWith(
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                        // Some space.
                        if (postData.content != null) SizedBox(height: 5.h),

                        //? This is fine.
                        Wrap(
                          spacing: 3,
                          children: postData.hashtags
                              .map(
                                (e) => IntrinsicWidth(
                                  child: Text(
                                    e,
                                    style: TextStyle(
                                      color: wayaTheme.colorScheme.primary,
                                      fontFamily: WayaConstants.fontFamily,
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),

                  // Some space.
                  SizedBox(height: 10.h),

                  //? If this has any kind of media here...
                  if (postData.media.isEmpty)
                    Container()
                  else
                    SizedBox(
                      height: 300.h, // Adjust based on your image size
                      child: Stack(
                        children: [
                          //? First the actual content that is being show.
                          PageView(
                            controller: pageController,
                            children: postData.media.map((resource) {
                              //? Just leave this as is.
                              // final resource = postData.media[index];

                              final index = postData.media.indexOf(resource);
                              if (resource.isEmpty) return const SizedBox();

                              // Ensure index is valid for videoControllers
                              if (index < 0 ||
                                  index >= videoControllers.length) {
                                return const SizedBox();
                              }

                              //? This is fine.
                              if (WayaFileExtensions.videos.contains(
                                WayaFileHelper.getFileExtension(resource),
                              )) {
                                final controller = videoControllers[index];
                                return Container(
                                  height: 300.h,
                                  width: screenSize.width * 0.90,
                                  padding: widget.padded
                                      ? EdgeInsets.symmetric(horizontal: 8.w)
                                      : EdgeInsets.zero,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.r),
                                    child: Stack(
                                      children: [
                                        //? First, the video itself.
                                        WayaVideoWidget.networkUrl(
                                          Uri.parse(resource),
                                          controller: controller,
                                          controls: WayaVideoControls.none,
                                        ),

                                        //? Now, that special thing on top that tells you it is playable.
                                        Positioned.fill(
                                          child: GestureDetector(
                                            onTap: () async {
                                              final result = await WayaNav.to(
                                                WayaVideoDetailScreen(
                                                  file: null,
                                                  videoUrl: resource,
                                                ),
                                              );

                                              //? Do nothing.
                                              if (result == null) return;
                                            },
                                            child: Center(
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.7),
                                                ),
                                                padding: const EdgeInsets.all(
                                                  8,
                                                ),
                                                child: Icon(
                                                  Icons.play_arrow,
                                                  size: 30.dg,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              //? Return this one.
                              return GestureDetector(
                                onTap: () async {
                                  final result =
                                      await WayaNavigationHelper.toImageDetailsScreen(
                                        null,
                                        [resource],
                                      );

                                  //? Do nothing.
                                  if (result == null) return;
                                },
                                child: Padding(
                                  padding: widget.padded
                                      ? EdgeInsets.symmetric(horizontal: 8.w)
                                      : EdgeInsets.zero,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.r),
                                    child: WayaImage(
                                      imageUrl: resource,
                                      fit: BoxFit.cover,
                                      width:
                                          screenSize.width -
                                          (widget.padded ? 15.w : 0),
                                      height: 300.h,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          //? Second, the buttons that can be used to go between
                          //? screens.
                          if (postData.media.length > 1)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                alignment: Alignment.center,
                                margin: widget.padded
                                    ? EdgeInsets.symmetric(horizontal: 8.w)
                                    : EdgeInsets.zero,
                                padding: EdgeInsets.symmetric(
                                  vertical: 10.h,
                                  horizontal: 15.w,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(60),
                                  borderRadius: BorderRadius.circular(6000.r),
                                ),
                                child: SmoothPageIndicator(
                                  effect: ExpandingDotsEffect(
                                    dotWidth: 16,
                                    dotHeight: 6,
                                    spacing: 4,
                                    dotColor:
                                        wayaTheme.colorScheme.greyColor200,
                                    activeDotColor:
                                        wayaTheme.colorScheme.primary,
                                  ),
                                  controller: pageController,
                                  count: postData.media.length,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                  //? Post actions: Like, Comment, Repost, Share
                  Padding(
                    padding: widget.padded
                        ? EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h)
                        : EdgeInsets.symmetric(vertical: 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        //? For liking a post.
                        PostActionType(
                          text:
                              '${WayaValueHelper.formatNumber(postData.likeCount)} ${WayaValueHelper.getComment(postData.likeCount, WayaPostAction.likes)}',
                          image: WayaAssets.images.pages.like2.path,
                          color: postData.isLiked == true
                              ? wayaTheme.colorScheme.primary
                              : wayaTheme.colorScheme.greyColor500,
                          onPressed: postData.isLiked == true
                              ? () {
                                  //? Perform the action on the post.
                                  pageNotifier.unlikePost(
                                    context,
                                    postId: postData.id,
                                  );

                                  //? Persist this engagement action.
                                  postEngagement(
                                    engagementMonitor,
                                    widget.data,
                                    -PostPoints.likedPoint.value,
                                  );
                                }
                              : () {
                                  //? Perform the action on the post.
                                  pageNotifier.likePost(
                                    context,
                                    postId: postData.id,
                                    userId: ConversationState.self.id,
                                  );

                                  //? Persist this engagement action.
                                  postEngagement(
                                    engagementMonitor,
                                    widget.data,
                                    PostPoints.likedPoint.value,
                                  );
                                },
                        ),

                        //? The action button for comments.
                        PostActionType(
                          text:
                              '${WayaValueHelper.formatNumber(postData.commentCount)} ${WayaValueHelper.getComment(postData.commentCount, WayaPostAction.comment)}',
                          image: WayaAssets.images.pages.comment2.path,
                          color: postData.commentCount == 0
                              ? wayaTheme.colorScheme.greyColor500
                              : wayaTheme.colorScheme.primary,
                          onPressed: () {
                            showComments(context);

                            // comment
                            postEngagement(
                              engagementMonitor,
                              widget.data,
                              PostPoints.commentPoint.value,
                            );
                          },
                        ),

                        //? For sharing a post.
                        PostActionType(
                          text:
                              '${WayaValueHelper.formatNumber(postData.shareCount)} ${WayaValueHelper.getComment(postData.shareCount, WayaPostAction.share)}',
                          image: WayaAssets.images.pages.share2.path,
                          color: postData.shareCount == 0
                              ? wayaTheme.colorScheme.greyColor500
                              : wayaTheme.colorScheme.primary,
                          onPressed: () {
                            print("Hello man ok ooo");
                            _sharePost(engagementMonitor, serviceNotifier, ref);
                          },
                        ),

                        //? For saving a post to booked posts.
                        PostActionType(
                          text: null,
                          image: WayaAssets.images.pages.actionSave.path,
                          color:
                              postData.isBookmarked ==
                                  true // bookmarksState.isSaved(postData.id)
                              ? wayaTheme.colorScheme.primary
                              : wayaTheme.colorScheme.greyColor500,
                          onPressed:
                              postData.isBookmarked ==
                                  true // bookmarksState.isSaved(postData.id)
                              ? () async {
                                  //? Bookmark this post.
                                  print("post id ${widget.data.id}");
                                  final result = await bookmarkNotifier
                                      .removeBookmark(widget.data.id);

                                  //? If this was not fine, leave.
                                  //   if (!result) return;
                                  // pageNotifier.get(widget.data.id);
                                  ref
                                      .read(userPostsProvider.notifier)
                                      .getPostsForUser(
                                        ConversationState.self.id,
                                      );

                                  // Record this user's choice to book this post.
                                  postEngagement(
                                    engagementMonitor,
                                    widget.data,
                                    -PostPoints.bookedPoint.value,
                                  );
                                }
                              : () async {
                                  //? Bookmark this post.
                                  final result = await bookmarkNotifier
                                      .bookmarkPost(postData.id);

                                  //? If this was not fine, leave.
                                  //  if (!result) return;

                                  // Record this user's choice to book this post.
                                  postEngagement(
                                    engagementMonitor,
                                    widget.data,
                                    PostPoints.bookedPoint.value,
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    //? If this is a repost
    if (widget.data.originalPost != null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Spacing before the first one.
          if (widget.index != 0) SizedBox(height: 15.h),

          //? First, the row for user title.
          Padding(
            padding: widget.padded
                ? EdgeInsets.only(left: 15.w, right: 15.w)
                : EdgeInsets.zero,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: 8.w,
              children: [
                //? First, the icon.
                WayaAssets.icons.actionReposted.svg(height: 18.sp),

                //? Second the user's name.
                Text(
                  "${widget.data.user?.fullname ?? "WayaGram User"} reposted this \n ${widget.data?.content ?? ""}",
                  style: wayaTheme.textTheme.bodyBold.copyWith(
                    color: wayaTheme.colorScheme.primary,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),

          // Some space.
          SizedBox(height: 15.h),

          //? Second, the post that was reposted.
          widget.data.originalPost != null
              ? Padding(
                  padding: widget.padded
                      ? EdgeInsets.only(left: 15.w, right: 15.w)
                      : EdgeInsets.zero,
                  child: WayaErrorWidget(
                    onError: (context, e) => const SizedBox(),
                    builder: (context) => WayaPostWidget(
                      data: widget.data.originalPost!,
                      index: 0,
                      padded: false,
                      repostPostModeldata: widget.data,
                      reposterUserId: widget.data.userId,
                      sourceType: 'repost',
                    ),
                  ),
                )
              : Text("Post has been deleted"),
        ],
      );
    }

    //? Return the post component itself.
    return postBody;
  }
}
