import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/waya_colors.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/features/group/data/model/join_request_model.dart';
import 'package:wayagram/features/group/data/model/page_base_request_model.dart';

class PageJoinRequestCard extends StatelessWidget {
  final VoidCallback accept;
  final VoidCallback reject;
  final PageFollowRequestModel joinRequest;
  const PageJoinRequestCard(
      {super.key,
      required this.reject,
      required this.accept,
      required this.joinRequest});

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    return Container(
      height: 60.h,
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.only(
        left: 10,
      ),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12), color: Colors.white),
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
                backgroundImage: joinRequest.user?.profilePicture == null
                    ? AssetImage(
                        '',
                      )
                    : SafeImageUtils.safeNetworkImage('${joinRequest.user?.profilePicture}'),
              ),
              const Gap(10),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${joinRequest.user?.firstName} ${joinRequest.user?.lastName}',
                    style: wayaTheme.textTheme.bodyMedium!.wayaCopyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.black),
                  ),
                  const Gap(5),
                  Text(
                    '${joinRequest.user?.email}',
                    style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: Theme.of(context).colorScheme.greyColor500),
                  ),
                ],
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    InkWell(
                      onTap: reject,
                      child: Container(
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: wayaTheme.colorScheme.error)),
                        child: Icon(
                          Icons.close,
                          color: wayaTheme.colorScheme.error,
                        ),
                      ),
                    ),
                    const Gap(10),
                    InkWell(
                      onTap: accept,
                      child: Container(
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: wayaTheme.colorScheme.success)),
                        child: Icon(
                          Icons.check,
                          color: wayaTheme.colorScheme.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
