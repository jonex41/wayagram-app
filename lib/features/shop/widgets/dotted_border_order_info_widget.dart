import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:gap/gap.dart';

class DottedBorderOrderInfoWidget extends StatelessWidget {
  final String title;
  final String description;

  const DottedBorderOrderInfoWidget({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        color: wayaTheme.colorScheme.greyColor300,
        radius: const Radius.circular(8),
        padding: const EdgeInsets.all(14),
        dashPattern: [5, 5],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle().wayaCopyWith(
                    color: wayaTheme.colorScheme.greyColor400, fontSize: 13.sp),
              ),
              const Gap(6),
              Text(
                description,
                style: TextStyle().wayaCopyWith(
                    color: wayaTheme.colorScheme.customBlack, fontSize: 14.sp),
              )
            ],
          ),
        ),
      ),
    );
  }
}
