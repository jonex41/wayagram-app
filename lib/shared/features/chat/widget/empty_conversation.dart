import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/waya_buttons.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/shared/features/chat/modal/start_conversation.dart';

class EmptyConversationsWidget extends StatelessWidget {
  final bool showButton;
  final String text, title;

  // Construct.
  const EmptyConversationsWidget({
    super.key,
    this.showButton = false,
    this.title = "No Conversations Yet",
    this.text = "Start a conversation with your friends or create a group chat",
  });

  /// Helper function used to initiate a conversation with a new person or group.
  void _startConversation(BuildContext context) async {
    final result = await WayaUtils.showModalSheet(
      context,
      child: StartConversationModal(),
    );
    if (result == null) return;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        WayaAssets.images.cEmptyConversation.image(
          height: 60,
          width: 60,
          fit: BoxFit.cover,
        ),
        const Gap(20),
        Text(
          title,
          style: WayaTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 24.sp,
          ),
        ),
        const Gap(10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            text,
            maxLines: 3,
            textAlign: TextAlign.center,
            style: WayaTextStyles.hintStyle,
          ),
        ),

        // Some space.
        if (showButton) ...[
          const Gap(10),
          WayaButton(
            callback: () => _startConversation(context),
            text: "Start a new chat",
          ),
        ]
      ],
    );
  }
}
