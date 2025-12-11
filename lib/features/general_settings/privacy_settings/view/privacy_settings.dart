import 'package:flutter/material.dart' hide Action;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:wayagram/core/components/waya_buttons.dart';
import 'package:wayagram/core/components/waya_scaffold.dart';
import 'package:wayagram/core/components/waya_select_field.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/core/theme/waya_colors.dart';
import 'package:wayagram/core/utils/waya_navigation.dart';
import 'package:wayagram/features/chat/dto/create_conversation_dto.dart';
import 'package:wayagram/features/chat/vm/conversation_vm.dart';
import 'package:wayagram/features/general_settings/privacy_settings/view/blocked_user_page.dart';

import 'package:wayagram/features/general_settings/privacy_settings/widget/privacy_widget.dart';
import 'package:wayagram/features/general_settings/profile/vm/profile_vm.dart';

class PrivacySettingsPage extends StatefulHookConsumerWidget {
  static const route = '/chat-call-page';

  const PrivacySettingsPage({super.key});
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _UgtHomeState();
}

class _UgtHomeState extends ConsumerState<PrivacySettingsPage> {
  bool userManagement = true;
  bool productInventory = true;
  bool bidQuotation = true;
  bool walletTransactions = true;

  Map<String, bool> userManagementField = {};

  @override
  Widget build(BuildContext context) {
    // final allowChatCall = useState(false);
    //  final onlyFriendContact = useState(true);
    final userState = ref.watch(profileVmProvider);
    final isPrivate = useState(false);
    useEffect(() {
      Future.delayed(Duration.zero, () {
        ref.read(profileVmProvider.notifier).getUserData().then((value) {
          print(
            "i am here ${userState.userAccountModel?.data?.userdata?.profile?.isPublic}",
          );
          isPrivate.value =
              !(userState.userAccountModel?.data?.userdata?.profile?.isPublic ??
                  true);
        });
      });
    }, []);

    return WayaScaffold(
      isLoading: false,
      isScrollable: true,
      title: "Privacy Settings",
      backgroundColor: WayaColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text("Privacy Settings"),
        leading: WayaBackButton(
          //onTap: onTapBackButton,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PrivacyWidget(
              title: "Private Account",
              value:
                  "Note! if you make your account private, only your followers will be able to view your posts and profile.",
              onSwitchChanged: (value) async {
                //? update the state
                isPrivate.value = value;
                final response = await ref
                    .read(profileVmProvider.notifier)
                    .updateProfile(
                      isPublic: !(isPrivate.value ?? true),
                      load: false,
                    );
                if (!response) {}
              },
              showSwitch: true,
              switchValue: isPrivate,
            ),
          ],
        ),
      ),
    );
  }
}
