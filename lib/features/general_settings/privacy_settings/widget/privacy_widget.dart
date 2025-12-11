import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/padding_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/waya_colors.dart';
import 'package:wayagram/core/theme/waya_textstyles.dart';

class PrivacyWidget extends StatelessWidget {
  final String title;
  final String value;
  final bool showSwitch;
  final bool makeSwitchInvicible;
  final ValueNotifier<bool>? switchValue;
  final ValueNotifier<String>? whoCanContactMe;
  final Function(bool)? onSwitchChanged;

  // Construct.
  const PrivacyWidget({
    required this.title,
    required this.value,
    required this.showSwitch,
    required this.switchValue,
    this.makeSwitchInvicible = false,
    this.whoCanContactMe,
    this.onSwitchChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    return Column(
      children: [
        Material(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: WayaTextStyles.hintStyleBold.wayaCopyWith(
                          color: wayaTheme.colorScheme.greyColor900,
                        ),
                      ),
                      SizedBox(
                        width: context.width * 0.5,
                        child: Text(
                          value,
                          style: WayaTextStyles.hintStyleBold.wayaCopyWith(
                            color: wayaTheme.colorScheme.greyColor500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: !showSwitch
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                whoCanContactMe?.value ?? "",
                                style: WayaTextStyles.hintStyleBold
                                    .wayaCopyWith(
                                      color: wayaTheme.colorScheme.greyColor500,
                                    ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: wayaTheme.colorScheme.greyColor400,
                            ),
                          ],
                        )
                      : !makeSwitchInvicible
                      ? Row(
                          children: [
                            Spacer(),
                            CupertinoSwitch(
                              activeTrackColor: WayaColors.primary,
                              value: switchValue!.value,
                              onChanged: (value) {
                                switchValue?.value = value;
                                onSwitchChanged?.call(value);
                              },
                            ),
                          ],
                        )
                      : Container(),
                ),
              ],
            ),
          ),
        ),
        const Gap(10),
      ],
    );
  }
}
