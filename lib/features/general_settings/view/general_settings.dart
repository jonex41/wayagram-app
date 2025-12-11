import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/config/environment.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/forgot_password/vm/credential_input_vm.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/general_settings/account_security/account_security.dart';
import 'package:wayagram/features/general_settings/chat_settings/view.dart';
import 'package:wayagram/features/general_settings/donation/donation_settings_page.dart';
import 'package:wayagram/features/general_settings/edit_interest/edit_interest.dart';
import 'package:wayagram/features/general_settings/event/event_settings_page.dart';
import 'package:wayagram/features/general_settings/group/group_setting_page.dart';
import 'package:wayagram/features/general_settings/page/page_general_setting_page.dart';
import 'package:wayagram/features/general_settings/post_settings/post_settings_page.dart';
import 'package:wayagram/features/general_settings/privacy_settings/view/privacy_settings.dart';
import 'package:wayagram/features/general_settings/friend_follower/view/friend_follower_page.dart';
import 'package:wayagram/features/general_settings/modals/logout.dart';
import 'package:wayagram/features/general_settings/notifications/view/default.dart';
import 'package:wayagram/features/general_settings/profile/vm/profile_vm.dart';
import 'package:wayagram/features/general_settings/quotation/quotation_settings_page.dart';
import 'package:wayagram/features/general_settings/reset_pin_page/verify_transaction_identity.dart';
import 'package:wayagram/features/general_settings/shop/shop_setting_page.dart';
import 'package:wayagram/features/referral/view/referral_page.dart';
import 'package:wayagram/features/role_access/view/role_access_page.dart';
import 'package:wayagram/features/support/views/chat.dart';
import 'package:wayagram/features/support/views/dispute.dart';
import 'package:wayagram/features/support/views/request.dart';
import 'package:wayagram/features/wallet/view/wallet_page.dart';

import '../../activity_logs/view/logs_and_audit.dart';
import '../data/model/model.dart';
import 'components/components.dart';

class GeneralSettingsPage extends ConsumerStatefulWidget {
  static const route = '/general-settings';
  final bool isFromHome;
  const GeneralSettingsPage({this.isFromHome = true, super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _GeneralSettingsPageState();
}

class _GeneralSettingsPageState extends ConsumerState<GeneralSettingsPage> {
  late final credentialNotifier = ref.read(credentialInputProvider.notifier);
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      ref.read(profileVmProvider.notifier).getUserData();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(profileVmProvider);
    return WayaScaffold(
      automaticallyImplyLeading: widget.isFromHome,
      isScrollable: true,
      onRefresh: () async {
        ref.read(profileVmProvider.notifier).getUserData();
      },
      //  isLoading: userState.isLoading,
      title: "General Settings",
      body: Column(
        spacing: 15,
        children: [
          GeneralSettingsProfileTile(),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              GeneralSettingsOptionModel(
                title: 'Wallet',
                iconPath: 'wallet',
                onTap: () => WayaNav.toNamed(WalletPage.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Referrals & Rewards',
                iconPath: 'confetti',
                onTap: () => WayaNav.toNamed(ReferralPage.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Roles & Access',
                iconPath: 'users',
                onTap: () => WayaNav.toNamed(RoleAccessPage.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Logs & Audit Trails',
                iconPath: 'history',
                onTap: () => WayaNav.toNamed(LogsAndAuditTrials.route),
              ),
            ],
          ),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              //
              GeneralSettingsOptionModel(
                title: 'Edit Profile',
                iconPath: 'edit',
                onTap: () => WayaNav.toNamed(
                  WayaAppRoutes.getProfileRoute(ConversationState.self.id),
                ),
              ),

              //
              GeneralSettingsOptionModel(
                title: 'Change Password',
                iconPath: 'password',
                onTap: () => {
                  WayaNav.toNamed(
                    VerifyTransactionIdentity.route,
                    arguments: "change-password",
                  ),
                },
              ),

              //
            ],
          ),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              GeneralSettingsOptionModel(
                title: 'Interests',
                iconPath: 'edit',
                onTap: () => WayaNav.toNamed(EditInterest.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Change Transaction PIN',
                iconPath: 'password',
                onTap: () => {
                  WayaNav.toNamed(
                    VerifyTransactionIdentity.route,
                    arguments: "change-transaction-pin",
                  ),
                },
              ),
              GeneralSettingsOptionModel(
                title: 'Set Transaction PIN',
                iconPath: 'password',
                onTap: () => {
                  WayaNav.toNamed(
                    VerifyTransactionIdentity.route,
                    arguments: "account-setting",
                  ),
                },
              ),
              /*   GeneralSettingsOptionModel(
                title: 'Privacy Settings',
                iconPath: 'shield_plus',
                onTap: () => WayaNav.toNamed(PrivacySettingsPage.route),
              ), */
              GeneralSettingsOptionModel(
                title: 'Profile Visibility',
                iconPath: 'user_settings',
                onTap: () => WayaNavigationHelper.showComingSoonModal(false),
              ),
            ],
          ),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              GeneralSettingsOptionModel(
                title: 'Wallet Security',
                iconPath: 'card_stacked',
                onTap: () => WayaNavigationHelper.showComingSoonModal(false),
              ),
              GeneralSettingsOptionModel(
                title: 'Account Security',
                iconPath: 'shield_star',
                onTap: () => WayaNav.toNamed(AccountSecurity.route),
              ),
            ],
          ),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              GeneralSettingsOptionModel(
                title: 'Privacy Settings',
                iconPath: 'shield_plus',
                onTap: () => WayaNav.toNamed(PrivacySettingsPage.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Notification Settings',
                iconPath: 'bell',
                onTap: () => WayaNav.toNamed(NotificationSettingsScreen.route),
              ),
            ],
          ),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              GeneralSettingsOptionModel(
                title: 'Chat Settings',
                iconPath: 'chat2',
                onTap: () => WayaNav.to(const ChatSettingsPage()),
              ),
              GeneralSettingsOptionModel(
                title: 'Friends & Followers',
                iconPath: 'users_group',
                onTap: () => WayaNav.toNamed(FriendFollowerPage.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Donation Settings',
                isRealPath: true,
                iconPath: WayaAssets.icons.mDonation.path,
                onTap: () => WayaNav.toNamed(DonationSettingsPage.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Quotation Settings',
                isRealPath: true,
                iconPath: WayaAssets.icons.mQuotation.path,
                onTap: () => WayaNav.toNamed(QuotationSettingsPage.route),
              ),
            ],
          ),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              GeneralSettingsOptionModel(
                title: 'Shop Settings',
                isRealPath: true,
                iconPath: WayaAssets.icons.mShop.path,
                onTap: () => WayaNav.toNamed(ShopSettingPage.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Event Settings',
                isRealPath: true,
                iconPath: WayaAssets.icons.mEvents.path,
                onTap: () => WayaNav.toNamed(EventSettingsPage.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Account Sync Settings',
                iconPath: 'bell',
                onTap: () => WayaNavigationHelper.showComingSoonModal(false),
              ),
            ],
          ),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              GeneralSettingsOptionModel(
                title: 'Post Settings',
                isRealPath: true,
                iconPath: WayaAssets.icons.csPost.path,
                onTap: () => WayaNav.toNamed(PostSettingsPage.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Live chat',
                iconPath: 'chat',
                onTap: () => WayaNavigationHelper.showComingSoonModal(false),
              ),
              GeneralSettingsOptionModel(
                title: 'Wayagram Live',
                isRealPath: true,
                iconPath: WayaAssets.icons.chat.path,
                onTap: () => WayaNavigationHelper.showComingSoonModal(false),
              ),
              GeneralSettingsOptionModel(
                title: 'Synchronization settings',
                iconPath: 'chat',
                onTap: () => WayaNavigationHelper.showComingSoonModal(false),
              ),
              GeneralSettingsOptionModel(
                title: 'Call settings',
                isRealPath: true,
                iconPath: WayaAssets.icons.chat.path,
                onTap: () => WayaNavigationHelper.showComingSoonModal(false),
              ),
              GeneralSettingsOptionModel(
                title: 'Page Settings',
                isRealPath: true,
                iconPath: WayaAssets.icons.mPages.path,
                onTap: () => WayaNav.toNamed(PageGeneralSetting.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Group Settings',
                isRealPath: true,
                iconPath: WayaAssets.icons.mGroup.path,
                onTap: () => WayaNav.toNamed(GroupSettingPage.route),
              ),
            ],
          ),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              GeneralSettingsOptionModel(
                title: 'Livechat support',
                iconPath: 'chat',
                onTap: () => WayaNav.toNamed(SupportChatScreen.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Support Request Form',
                iconPath: 'paper',
                onTap: () => WayaNav.toNamed(SupportRequestScreen.route),
              ),
              GeneralSettingsOptionModel(
                title: 'Dispute Management',
                iconPath: 'info',
                onTap: () => WayaNav.toNamed(SupportDisputeScreen.route),
              ),
            ],
          ),
          GeneralSettingsOptionTile(
            genSettingsOption: [
              GeneralSettingsOptionModel(
                title: 'Log Out',
                iconPath: 'logout',
                onTap: () =>
                    WayaUtils.showModalSheet(context, child: LogoutDialog()),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Text(
                  "v${snapshot.data?.version ?? 'Unknown'}-${Environment.isProduction ? "live" : "test"}",
                  textAlign: TextAlign.center,
                  style: WayaTextStyles.bodySmall.copyWith(
                    color: WayaColors.greyColor400,
                    fontSize: 14.sp,
                  ),
                );
              }
              return CircularProgressIndicator();
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
