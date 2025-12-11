import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/data/secure_data_source.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/account_creation/data/model/business_account_model.dart';
import 'package:wayagram/features/auth/account_creation/vm/successful_setup_vm.dart';
import 'package:wayagram/features/auth/data/repo/auth_repository.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/general_settings/notifications/controller/notification_settings_controller.dart';
import 'package:wayagram/features/general_settings/notifications/vm/notification_settings_vm.dart';
import 'package:wayagram/features/general_settings/profile/data/model/user_account_model.dart';
import 'package:wayagram/features/general_settings/profile/data/repo/profile_repo.dart';
import 'package:wayagram/shared/features/follow/notifier/self.dart';
import 'package:wayagram/shared/features/shop/resource/shop_resource.dart';

part 'splash_screen_vm.g.dart';

@riverpod
class SplashScreen extends _$SplashScreen {
  final WayaSecureDataSource _secureDataSource = WayaSecureDataSource();

  @override
  void build() {
    // No initial state needed for splash screen logic
  }

  Future<void> getUserData() async {
    try {
      // Batch secure data retrieval for better performance
      final futures = await Future.wait([
        _secureDataSource.getToken(),
        _secureDataSource.getUserId(),
      ]);

      final authToken = futures[0];
      final userId = futures[1];

      // Early returns for invalid authentication
      if (authToken?.isEmpty ?? true) {
        return WayaNav.toNamed("/onboarding");
      }
      if (userId?.isEmpty ?? true) {
        return WayaNav.toNamed(LoginCoverPage.route);
      }

      // Get new token and user data concurrently
      final profileRepo = ref.read(profileRepositoryProvider);
      final userDataFuture = profileRepo.getUserDataRepo(userId: userId!);
      final tokenRefreshFuture = getNewToken();

      // Wait for both operations
      final results = await Future.wait([
        userDataFuture,
        tokenRefreshFuture,
      ]);

      final response = results[0] as dynamic;

      if (!response.success) {
        return WayaNav.replaceNamed(LoginCoverPage.route);
      }

      final userAccountModel = UserAccountModel.fromJson(response.data);
      final userData = userAccountModel.data?.userdata;

      // Update UI state
      final setupVm = ref.read(successfulSetupProvider.notifier);
      setupVm.state = setupVm.state.copyWith(user: userData);

      // Set initial user state
      ConversationState.setSelf(
        userData?.user,
        userData?.profile,
        userData?.business,
      );

      // Parallel execution of non-critical operations
      final backgroundTasks = <Future>[];

      // Shop configuration (non-blocking)
      backgroundTasks.add(_safeExecute(() async {
        await ShopResource.configureShop(ConversationState.self.id);
        await ShopResource.getShopCategories();
      }));

      // Follow provider initialization (non-blocking)
      backgroundTasks.add(_safeExecute(() => myFollowProvider.getIfEmpty()));

      // Notification settings (non-blocking)
      backgroundTasks.add(_safeExecute(() async {
        final notificationSettings =
            ref.read(notificationSettingsProvider.notifier);
        await notificationSettings
            .getSettings(NotificationSettingsController.instance);
      }));

      // Handle business account data if needed
      Future<void>? businessDataFuture;
      if (userData?.user?.accountType == UserAccountType.business) {
        businessDataFuture = _loadBusinessData(profileRepo, userId, setupVm);
      }

      // Execute background tasks without blocking navigation
      _executeInBackground(backgroundTasks);

      // Wait for business data if needed before navigation
      if (businessDataFuture != null) {
        await businessDataFuture;
      }

      WayaNav.replaceNamed(BottomView.route);
    } catch (e) {
      // Log error in debug mode
      debugPrint('getUserData error: $e');
      WayaNav.replaceNamed(LoginCoverPage.route);
    }
  }

  // Helper method for safe execution with error handling
  Future<void> _safeExecute(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (e) {
      debugPrint('Background operation failed: $e');
    }
  }

  // Execute tasks in background without blocking
  void _executeInBackground(List<Future> tasks) {
    Future.wait(tasks).catchError((e) {
      debugPrint('Background tasks failed: $e');
      return <dynamic>[]; // Return empty list to satisfy return type
    });
  }

  // Extract business data loading logic
  Future<void> _loadBusinessData(
      dynamic profileRepo, String userId, dynamic setupVm) async {
    try {
      final bizResponse = await profileRepo.getBusinessDataRepo(userId: userId);

      if (bizResponse.success) {
        final bizData = BusinessAccountData.fromJson(bizResponse.data["data"]);

        ConversationState.setSelf(
          ConversationState.self
              .copyWith(accountType: UserAccountType.business),
          null,
          BusinessDetailsModel.fromJson(bizResponse.data["data"]),
        );

        setupVm.state = setupVm.state.copyWith(business: bizData);
        await _secureDataSource.saveBusinessId(bizData.businessId);
      }
    } catch (e) {
      debugPrint('Business data loading failed: $e');
    }
  }

  Future<void> getNewToken() async {
    try {
      final refreshToken = await _secureDataSource.getRefreshToken();
      final authRepository = ref.read(authRepositoryProvider);
      final response = await authRepository.refreshToken(token: refreshToken!);
      if (response.success) {
        final newToken = response.data['data']['token']['token'];
        final newRefreshToken = response.data['data']['token']['refreshToken'];

        await _secureDataSource.saveToken(newToken);
        await _secureDataSource.saveRefreshToken(newRefreshToken);
      }
    } catch (_) {}
  }

  void runStartUpLogic() async {
    await getUserData();
  }
}
