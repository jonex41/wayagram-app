import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/waya_navigation.dart';

class WayaErrorDialog extends StatelessWidget {
  final String title;
  final String subtitle;

  // Construct.
  const WayaErrorDialog({
    super.key,
    required this.title,
    this.subtitle = '',
  });

  // This is fine.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: width,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Gap(30.h),
              Align(
                alignment: Alignment.center,
                child: WayaAssets.icons.erError.svg(
                  colorFilter: ColorFilter.mode(
                    theme.colorScheme.error,
                    BlendMode.srcIn,
                  ),
                  height: 80,
                  width: 80,
                ),
              ),
              Gap(10.h),
              Align(
                alignment: Alignment.center,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.customBlack,
                  ),
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                Gap(5.h),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.greyColor400,
                    ),
                  ),
                ),
              ],
              Gap(25.h),
              WayaButton(
                color: theme.colorScheme.primary,
                callback: WayaNav.goBack,
                text: "Close",
              ),
              Gap(25.h),
            ],
          ),
        ),
      ),
    );
  }
}
