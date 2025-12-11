import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/pages/state/page_state.dart';
import 'package:wayagram/features/pages/view/page_approval_screen.dart';
import 'package:wayagram/features/pages/view/report_page.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/features/promotion/data/models/promotion_service_type.dart';
import 'package:wayagram/features/promotion/views/promote.dart';
import 'package:wayagram/features/promotion/vm/create_promotion_vm.dart';
import 'package:wayagram/shared/cache/page.dart';
import 'package:wayagram/shared/features/pages/notifier/page_notifier.dart';
import 'edit_page_info.dart';
import 'page_post.dart';
import 'team_page.dart';
import 'package:wayagram/shared/features/profile/model/pages.dart';

class PrivatePage extends ConsumerStatefulWidget {
  final PageModel page;

  const PrivatePage({super.key, required this.page});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PrivatePageState();
}

class _PrivatePageState extends ConsumerState<PrivatePage>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;

  @override
  void initState() {
    ref.read(pageVmProvider.notifier).getPageMember(widget.page.id);
    ref.read(pageVmProvider.notifier).updatePageViewCount(widget.page.id);
    ref.read(pageVmProvider.notifier).getJoinRequest(widget.page.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    print(widget.page.toJson());
    final wayaTheme = Theme.of(context);
    final viewModel = ref.watch(pageVmProvider);


    //? Return this component.
    final page = wayaPageCache.getCachedData(widget.page.id) ?? widget.page;
    
    //? Our component.
    return WayaScaffold(
      padding: EdgeInsets.zero,
      isLoading: viewModel.isLoading,
      isScrollable: true,
      appBarTrailing: Row(
        spacing: 12.w,
        children: [
          InkWell(
            onTap: () {
              WayaNav.toNamed(
                '/searchGroupAndPage',
                arguments: {'pageId': page.id, 'name': 'page'},
              );
            },
            child: WayaAssets.icons.genSet.search.svg(fit: BoxFit.none),
          ),
          InkWell(
            onTap: () => SharePlus.instance.share(
              ShareParams(
                text: WayaValueHelper.getShareableUrl(
                  WayaAppRoutes.getPageDetailsPage(page.id),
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
            child: WayaAssets.icons.genSet.moreHorz.svg(fit: BoxFit.none),
            itemBuilder: (context) {
              return [
                PopupMenuItem<int>(
                  value: 0,
                  onTap: () {
                    WayaNav.toNamed(
                      '/pageSetting',
                      arguments: {
                        'pageId': page.id,
                        "isPublic": page.isPublic,
                        "commentPermission": page.everyoneCanComment,
                        "adminsCanCreate": page.adminsCanCreate,
                      },
                    );
                  },
                  child: WayaActionNav(
                    context: context,
                    asset: SvgPicture.asset('assets/images/pages/setting.svg'),
                    text: "Page settings",
                    color: wayaTheme.colorScheme.customBlack,
                  ),
                ),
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
                if (page.ownerId == ConversationState.self.id)
                  PopupMenuItem<int>(
                    value: 2,
                    onTap: () async {
                      WayaUtils.showModalSheet(
                        context,
                        child: ReportPage(
                          statuses: pageReport,
                          currentStatus: "",
                          pageId: page.id,
                        ),
                      );
                    },
                    child: WayaActionNav(
                      context: context,
                      asset: SvgPicture.asset('assets/images/pages/flag.svg'),
                      text: "  Report Page",
                      color: wayaTheme.colorScheme.customBlack,
                    ),
                  ),
                PopupMenuItem<int>(
                  value: 1,
                  onTap: () async {
                    await ref
                        .read(pageNotifierProvider.notifier)
                        .deletePage(page.id);
                    WayaNav.goBack();
                  },
                  child: WayaActionNav(
                    context: context,
                    asset: SvgPicture.asset(
                      'assets/images/pages/delete.svg',
                      colorFilter: ColorFilter.mode(
                        wayaTheme.colorScheme.error500,
                        BlendMode.srcIn,
                      ),
                      height: 16,
                    ),
                    text: "Delete Page",
                    color: wayaTheme.colorScheme.error500,
                  ),
                ),
              ];
            },
          ),
          const Gap(8),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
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
                                'assets/images/pages/image_placeholder.png',
                              ),
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  const Gap(15),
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
              Positioned(
                left: 16.w,
                top: 190,
                child: WayaDp(
                  radius: 30.r,
                  image: page.profileImage,
                  isSelf: false,
                  isEdit: false,
                ),
              ),
            ],
          ),
          const Gap(10),
          Padding(
            padding: const EdgeInsets.only(left: 15, right: 15, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(page.name, style: wayaTheme.textTheme.bodyMedium),

                //? The description.
                Text(
                  page.description,
                  style: wayaTheme.textTheme.bodyMedium!.wayaCopyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: wayaTheme.colorScheme.greyColor500,
                  ),
                ),
                Gap(10.h),

                //? Our followers.
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        WayaNav.toNamed(
                          '/pageFollowerScreen',
                          arguments: {'pageId': page.id},
                        );
                      },
                      child: actionType(
                        WayaValueHelper.formatNumber(page.followerCount),
                        'Followers',
                      ),
                    ),

                    //? This is fine.
                    const Gap(10),

                    actionType(
                      WayaValueHelper.formatNumber(viewModel.postCount ?? 0),
                      'Posts',
                    ),
                  ],
                ),
                const Gap(10),
                Row(
                  children: [
                    WayaTabButton(
                      isSelected: _selectedIndex == 0,
                      text: 'Posts',
                      onTap: () => setState(() => _selectedIndex = 0),
                    ),
                    WayaTabButton(
                      isSelected: _selectedIndex == 1,
                      text: 'Approval',
                      onTap: () => setState(() => _selectedIndex = 1),
                    ),
                    WayaTabButton(
                      isSelected: _selectedIndex == 2,
                      text: 'Team',
                      onTap: () => setState(() => _selectedIndex = 2),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Gap(5.h),
          _selectedIndex == 0
              ? PagePost(pageId: page.id)
              : _selectedIndex == 1
              ? PageApprovalScreen(pageId: page.id)
              : TeamPage(pageId: page.id, page:page),
        ],
      ),
      floatingActionButton: !viewModel.isAdmin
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
          : viewModel.isAdmin && viewModel.adminCanCreate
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

  Widget actionType(String txt, String txt2, {Function()? onPressed}) {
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
