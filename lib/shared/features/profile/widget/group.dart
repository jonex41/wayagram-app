import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/shared/cache/group.dart';
import 'package:wayagram/shared/features/group/notifier/group_notifier.dart';
import 'package:wayagram/shared/features/profile/model/groups.dart';

class SingleGroupWidget extends StatefulWidget {
  final GroupModel group;
  final int index;
  final bool vertical;

  // Construct.
  const SingleGroupWidget({
    super.key,
    required this.group,
    required this.index,
    this.vertical = false,
  });

  @override
  State<SingleGroupWidget> createState() => _SingleGroupWidgetState();
}

class _SingleGroupWidgetState extends State<SingleGroupWidget> {
  final loadingController = ValueNotifier(false);

  @override
  void dispose() {
    loadingController.dispose();
    super.dispose();
  }

  void _toGroup() {
    WayaNav.toNamed(WayaAppRoutes.getGroupDetailsPage(widget.group.id));
  }

  Future<void> _joinGroup() async {
    if (myGroupNotifier.isMemberOf(widget.group.id)) {
      await myGroupNotifier.leaveGroup(widget.group.id);
    }

    //? Then, join the group.
    else {
      await myGroupNotifier.joinGroup(widget.group.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final group = wayaGroupCache.getCachedData(widget.group.id);

    return ValueListenableBuilder(
        valueListenable: wayaGroupCache,
        builder: (context, redraws, _) {
          if (group == null) {
            return SizedBox();
          }
          if (widget.vertical) {
            return InkWell(
              splashColor: wayaTheme.colorScheme.primary.withAlpha(30),
              focusColor:
                  const Color.fromARGB(255, 179, 173, 170).withAlpha(30),
              highlightColor: wayaTheme.colorScheme.primary.withAlpha(30),
              borderRadius: BorderRadius.circular(12.r),
              onTap: _toGroup,
              child: Container(
                margin: widget.index == 0
                    ? EdgeInsets.zero
                    : const EdgeInsets.only(left: 10),
                width: 150.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: wayaTheme.colorScheme.greyColor200),
                ),
                child: ValueListenableBuilder(
                    valueListenable: wayaGroupCache,
                    builder: (context, redraws, _) {
                      final group =
                          wayaGroupCache.getCachedData(widget.group.id) ??
                              widget.group;
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            WayaImage(
                              imageUrl:
                                  group.profileImage ?? group.coverImage ?? '',
                              height: 60.dg,
                              width: 60.dg,
                              radius: BorderRadius.circular(12),
                            ),
                            Gap(8.h),
                            Flexible(
                              child: Text(
                                group.name,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: wayaTheme.textTheme.bodyMedium!.copyWith(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: wayaTheme.colorScheme.black,
                                ),
                              ),
                            ),
                            Gap(2.h),
                            Flexible(
                              child: Text(
                                "${WayaValueHelper.formatNumber(group.memberCount)} members",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: wayaTheme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: wayaTheme.colorScheme.greyColor500,
                                ),
                              ),
                            ),
                            Gap(4.h),
                            if (group.ownerId != ConversationState.self.id)
                              SizedBox(
                                width: 70.w,
                                child: WayaProgressiveButton(
                                  notifier: loadingController,
                                  callback: _joinGroup,
                                  text: myGroupNotifier.isMemberOf(group.id)
                                      ? "Leave"
                                      : "Join",
                                  height: 28.h,
                                  textStyle:
                                      wayaTheme.textTheme.titleMedium?.copyWith(
                                    color: wayaTheme.colorScheme.white,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
              ),
            );
          }
          // Build and return our component.
          return InkWell(
            splashColor: wayaTheme.colorScheme.primary.withAlpha(30),
            focusColor: const Color.fromARGB(255, 179, 173, 170).withAlpha(30),
            highlightColor: wayaTheme.colorScheme.primary.withAlpha(30),
            borderRadius: BorderRadius.circular(12.r),
            onTap: _toGroup,
            child: Container(
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: wayaTheme.colorScheme.greyColor200,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 5.h,
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.only(left: 0, right: 0),
                      leading: CircleAvatar(
                        radius: 40,
                        backgroundColor: wayaTheme.colorScheme.greyColor100,
                        child: ClipOval(
                          child: WayaImage(
                            imageUrl: group.profileImage ?? "",
                            height: 60,
                            width: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      trailing: group.ownerId == ConversationState.self.id
                          ? null
                          : SizedBox(
                              width: 70.w,
                              child: IntrinsicHeight(
                                child: WayaProgressiveButton(
                                  notifier: loadingController,
                                  callback: _joinGroup,
                                  text: myGroupNotifier.isMemberOf(group.id)
                                      ? "Leave"
                                      : "Join",
                                  height: 30.h,
                                  textStyle:
                                      wayaTheme.textTheme.titleMedium?.copyWith(
                                    color: wayaTheme.colorScheme.white,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                      title: Text(
                        group.name,
                        style: wayaTheme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: wayaTheme.colorScheme.black,
                        ),
                      ),
                      subtitle: Text(
                        "${WayaValueHelper.formatNumber(group.memberCount)} members",
                        style: wayaTheme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: wayaTheme.colorScheme.greyColor500,
                        ),
                      ),
                    ),

                    // Finally, the group's description.
                    Padding(
                      padding: const EdgeInsets.only(left: 15),
                      child: Text(
                        group.description,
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
                )),
          );
        });
  }
}
