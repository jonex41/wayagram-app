import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/features/group/data/model/group_invitation_model.dart';

class InvitationCard extends StatelessWidget {
  const InvitationCard(
      {super.key,
      required this.group,
      required this.wayaTheme,
      required this.ref,
      required this.accept,
      required this.reject});

  final GroupInvitationModelDocs group;
  final ThemeData wayaTheme;
  final WidgetRef ref;
  final VoidCallback accept;
  final VoidCallback reject;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12), color: Colors.white),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: WayaColors.greyColor100,
            backgroundImage: group.group?.profileImage == null
                ? AssetImage("assets/images/pages/image_placeholder.png")
                : SafeImageUtils.safeNetworkImage('${group.group?.profileImage}'),
          ),
          Gap(10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${group.group?.name?.capitalizeFirst}',
                  maxLines: 1,
                  style: wayaTheme.textTheme.bodyMedium!.wayaCopyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.black,
                      overflow: TextOverflow.ellipsis),
                ),
                Gap(2),
                Text(
                  '${group.group?.description?.capitalizeFirst}',
                  maxLines: 1,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .wayaCopyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: Theme.of(context).colorScheme.greyColor500,
                          overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          Gap(10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: reject,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: wayaTheme.colorScheme.error)),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: wayaTheme.colorScheme.error,
                  ),
                ),
              ),
              SizedBox(width: 8),
              InkWell(
                onTap: accept,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: wayaTheme.colorScheme.success)),
                  child: Icon(
                    Icons.check,
                    size: 16,
                    color: wayaTheme.colorScheme.success,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
