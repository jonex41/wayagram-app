import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/shared/cache/page.dart';
import 'package:wayagram/shared/features/pages/notifier/page_notifier.dart';
import 'package:wayagram/shared/features/profile/model/pages.dart';

class SinglePageWidget extends ConsumerStatefulWidget {
  final PageModel page;
  final int index;
  final bool vertical;

  // Construct.
  const SinglePageWidget({
    super.key,
    required this.page,
    required this.index,
    this.vertical = false,
  });

  @override
  ConsumerState<SinglePageWidget> createState() => _SinglePageWidgetState();
}

class _SinglePageWidgetState extends ConsumerState<SinglePageWidget> {
  final loadingController = ValueNotifier(false);

  @override
  void dispose() {
    loadingController.dispose();
    super.dispose();
  }

  void _toPage() {
    final notifier = ref.read(pageVmProvider.notifier);
    notifier.updateAdminCanCreate(widget.page.adminsCanCreate??false);
    WayaNav.toNamed(WayaAppRoutes.getPageDetailsPage(widget.page.id));
  }

  Future<void> _followPage() async {
    final notifier = ref.read(pageNotifierProvider.notifier);
    if (notifier.isMemberOf(widget.page.id)) {
      await notifier.unfollowPage(widget.page.id);
    } else {
      await notifier.followPage(widget.page.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);

    return ValueListenableBuilder(
      valueListenable: wayaPageCache,
      builder: (context, redraws, _) {
        final page = wayaPageCache.getCachedData(widget.page.id);
        if (page == null) {
          return SizedBox();
        }
        if (widget.vertical) {
          return InkWell(
            splashColor: wayaTheme.colorScheme.primary.withAlpha(30),
            focusColor: const Color.fromARGB(255, 179, 173, 170).withAlpha(30),
            highlightColor: wayaTheme.colorScheme.primary.withAlpha(30),
            borderRadius: BorderRadius.circular(12.r),
            onTap: _toPage,
            child: Container(
              margin: widget.index == 0
                  ? EdgeInsets.zero
                  : const EdgeInsets.only(left: 10),
              width: 150.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: wayaTheme.colorScheme.greyColor200),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  WayaImage(
                    imageUrl: page.profileImage ?? page.coverImage ?? '',
                    height: 70.dg,
                    width: 70.dg,
                    radius: BorderRadius.circular(12),
                  ),
                  Gap(10.h),
                  Text(
                    page.name,
                    overflow: TextOverflow.ellipsis,
                    style: wayaTheme.textTheme.bodyMedium!.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: wayaTheme.colorScheme.black,
                    ),
                  ),
                  Gap(3.h),
                  Text(
                    "${WayaValueHelper.formatNumber(page.followerCount)} followers",
                    style: wayaTheme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: wayaTheme.colorScheme.greyColor500,
                    ),
                  ),
                  Gap(15.h),
                  if (page.ownerId != ConversationState.self.id)
                    SizedBox(
                      width: 70.w,
                      child: IntrinsicHeight(
                        child: WayaProgressiveButton(
                          notifier: loadingController,
                          callback: _followPage,
                          text:
                              ref
                                  .read(pageNotifierProvider.notifier)
                                  .isMemberOf(widget.page.id)
                              ? "Unfollow"
                              : "Follow",
                          height: 30.h,
                          textStyle: wayaTheme.textTheme.titleMedium?.copyWith(
                            color: wayaTheme.colorScheme.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }

        // Build and return our component.
        return InkWell(
          splashColor: wayaTheme.colorScheme.primary.withAlpha(30),
          focusColor: const Color.fromARGB(255, 179, 173, 170).withAlpha(30),
          highlightColor: wayaTheme.colorScheme.primary.withAlpha(30),
          borderRadius: BorderRadius.circular(12.r),
          onTap: _toPage,
          child: Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: wayaTheme.colorScheme.greyColor200),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5.h,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.only(left: 0, right: 0),
                  leading: CircleAvatar(
                    radius: 40,
                    backgroundColor: wayaTheme.colorScheme.greyColor100,
                    child: ClipOval(
                      child: WayaImage(
                        imageUrl: page.profileImage ?? "",
                        height: 60,
                        width: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      SizedBox(
                        width: 100.sp,
                        child: Text(
                          page.name,
                          overflow: TextOverflow.ellipsis,
                          style: wayaTheme.textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: wayaTheme.colorScheme.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    "${WayaValueHelper.formatNumber(page.followerCount)} followers",
                    style: wayaTheme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: wayaTheme.colorScheme.greyColor500,
                    ),
                  ),
                  trailing: page.ownerId == ConversationState.self.id
                      ? null
                      : SizedBox(
                          width: 70.w,
                          child: IntrinsicHeight(
                            child: WayaProgressiveButton(
                              notifier: loadingController,
                              callback: _followPage,
                              text:
                                  ref
                                      .read(pageNotifierProvider.notifier)
                                      .isMemberOf(widget.page.id)
                                  ? "Unfollow"
                                  : "Follow",
                              height: 30.h,
                              textStyle: wayaTheme.textTheme.titleMedium
                                  ?.copyWith(
                                    color: wayaTheme.colorScheme.white,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: Text(
                    page.description,
                    maxLines: 2,
                    style: wayaTheme.textTheme.bodyMedium!.copyWith(
                      fontSize: 14.sp,
                      overflow: TextOverflow.ellipsis,
                      fontWeight: FontWeight.w400,
                      color: wayaTheme.colorScheme.greyColor500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
