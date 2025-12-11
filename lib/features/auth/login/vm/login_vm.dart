import 'package:flutter/material.dart';
import 'dart:developer';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:wayagram/core/components/modals/error.dart';
import 'package:wayagram/core/components/waya_snackbar.dart';
import 'package:wayagram/core/controller/preloader.dart';
import 'package:wayagram/core/data/local_data_source.dart';
import 'package:wayagram/core/data/secure_data_source.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/account_creation/data/model/business_account_model.dart';
import 'package:wayagram/features/auth/account_creation/vm/successful_setup_vm.dart';
import 'package:wayagram/features/auth/account_creation/vm/verify_account_vm.dart';
import 'package:wayagram/features/auth/data/repo/auth_repository.dart';
import 'package:wayagram/features/auth/login/model/user_model.dart';
import 'package:wayagram/features/auth/verify_email/verify_email.dart';
import 'package:wayagram/features/general_settings/notifications/controller/notification_settings_controller.dart';
import 'package:wayagram/features/general_settings/notifications/vm/notification_settings_vm.dart';
import 'package:wayagram/features/general_settings/profile/data/model/user_account_model.dart';
import 'package:wayagram/features/general_settings/profile/data/repo/profile_repo.dart';
import 'package:wayagram/features/notifications/vm/notification_vm.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/shared/features/follow/notifier/self.dart';
import 'package:wayagram/shared/features/shop/resource/shop_resource.dart';

part 'login_vm.g.dart';

class LoginState {
  final bool isPasswordFocused;
  final bool isLoading;
  final bool isPasswordVisible;
  final UserModel? userData;

  LoginState({
    this.isPasswordFocused = false,
    this.isLoading = false,
    this.isPasswordVisible = false,
    this.userData,
  });

  LoginState copyWith({
    bool? isPasswordFocused,
    bool? isLoading,
    bool? isPasswordVisible,
    UserModel? userData,
    TextEditingController? emailController,
    TextEditingController? passwordController,
  }) {
    return LoginState(
      isPasswordFocused: isPasswordFocused ?? this.isPasswordFocused,
      isLoading: isLoading ?? this.isLoading,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      userData: userData ?? this.userData,
    );
  }
}

@riverpod
class Login extends _$Login {
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  @override
  LoginState build() {
    return LoginState();
  }

  void togglePasswordVisibility() {
    state = state.copyWith(isPasswordVisible: !state.isPasswordVisible);
  }

  void setPasswordFocus(bool hasFocus) {
    state = state.copyWith(isPasswordFocused: hasFocus);
  }

  Future<void> signinWithApple() async {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );

    oauthSignIn(token: credential.identityToken.toString(), authType: 'APPLE');
  }

  Future<void> signinWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      debugPrint("User cancelled sign-in");
      return;
    }

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    log(googleAuth.idToken ?? "");

    await oauthSignIn(authType: 'GOOGLE', token: googleAuth.idToken ?? '');
  }

  Future<void> oauthSignIn({
    required String token,
    required String authType,
  }) async {
    try {
      WayaPreloaderController.instance.show();

      final authRepository = ref.read(authRepositoryProvider);
      final response = await authRepository.oauth(token, authType);

      if (response.success) {
        await getUserInfo(data: response.data);
      } else {
        if (response.data != null && response.data['responseCode'] == 404) {
          return WayaSnackBar.showToast("User does not exist");
        } else {
          throw "Error";
        }
      }
    } catch (_) {
    } finally {
      WayaPreloaderController.instance.hide();
    }
  }

  Future<void> onSubmit({
    required String? email,
    required String? password,
  }) async {
    try {
      WayaPreloaderController.instance.show();

      final authRepository = ref.read(authRepositoryProvider);
      final response = await authRepository.login(
        isBusinessLogin: false,
        email: email?.trim(),
        password: password ?? '',
      );
      print(response.data);
      if (response.success) {
        await getUserInfo(data: response.data);
        WayaPreloaderController.instance.hide();
        final notificationVm = ref.read(notificationProvider.notifier);
        notificationVm.sendDeviceToken().then((value) {
          WayaLocalDataSource().saveDeviceToken(WayaValueHelper.createUid());
        });
        //  print("looo");
      } else {
        WayaPreloaderController.instance.hide();
        if (response.data != null && response.data['responseCode'] == 625) {
          await ref
              .read(verifyAccountProvider.notifier)
              .resendOtpForRegisteredButNotVerifiedUser(email: email ?? '');

          WayaNav.toNamed(VerifyEmail.route, arguments: email);
        } else {
          if (WayaNav.context.mounted) {
            WayaUtils.showModalSheet(
              WayaNav.context,
              child: WayaErrorDialog(title: response.responseCodeError ?? ''),
            );
          }
        }
      }
    } catch (_) {}
  }

  Future<void> getUserInfo({required dynamic data}) async {
    final remoteUserData = UserModel.fromJson(data);

    // Early return for 2FA requirement
    if (remoteUserData.data?.userdata?.user?.twoFactorEnabled == true &&
        remoteUserData.data?.token == null) {
      final email = Uri.encodeComponent(
        remoteUserData.data?.userdata?.user?.email ?? '',
      );
      WayaNav.toNamed(WayaAppRoutes.get2FaScreen(email), arguments: "login");
      WayaPreloaderController.instance.hide();
      return;
    }

    state = state.copyWith(userData: remoteUserData);

    // Batch data source operations
    final localDataSource = WayaLocalDataSource();
    final secureDataSource = WayaSecureDataSource();
    final userId = remoteUserData.data?.userdata?.user?.id as String;

    // Concurrent local data saving
    final localSaveFuture = Future.wait([
      Future.sync(() => localDataSource.saveUserId(userId)),
      secureDataSource.saveUserId(userId),
      secureDataSource.saveToken(remoteUserData.data?.token?.token as String),
      secureDataSource.saveRefreshToken(
        remoteUserData.data?.token?.refreshToken as String,
      ),
    ]);

    if (remoteUserData.data != null) {
      // Set initial user state
      ConversationState.setSelf(
        remoteUserData.data?.userdata?.user,
        remoteUserData.data?.userdata?.profile,
        remoteUserData.data?.userdata?.business,
      );

      // Critical data saving and user data retrieval concurrently
      final profileRepo = ref.read(profileRepositoryProvider);
      final setupVm = ref.read(successfulSetupProvider.notifier);

      final criticalOperations = await Future.wait([
        localSaveFuture,
        profileRepo.getUserDataRepo(userId: userId),
      ]);

      final userDataResponse = criticalOperations[1] as dynamic;

      // Background tasks that don't block navigation
      final backgroundTasks = <Future>[];

      // Shop configuration (non-blocking)
      backgroundTasks.add(
        _safeExecute(() async {
          await ShopResource.configureShop(ConversationState.self.id);
          await ShopResource.getShopCategories();
        }),
      );

      // Follow provider initialization (non-blocking)
      backgroundTasks.add(_safeExecute(() => myFollowProvider.getIfEmpty()));

      // Notification operations (non-blocking)
      backgroundTasks.add(_safeExecute(() => _handleNotifications()));

      // Handle user account data if successful
      Future<void>? businessDataFuture;
      if (userDataResponse.success) {
        final userAccountModel = UserAccountModel.fromJson(
          userDataResponse.data,
        );
        setupVm.state = setupVm.state.copyWith(
          user: userAccountModel.data?.userdata,
        );

        // Handle business account data if needed
        if (userAccountModel.data?.userdata?.user?.accountType ==
            UserAccountType.business) {
          businessDataFuture = _loadBusinessData(
            profileRepo,
            userId,
            setupVm,
            secureDataSource,
          );
        }
      }

      // Execute background tasks without blocking navigation
      _executeInBackground(backgroundTasks);

      // Wait for business data if needed before navigation
      if (businessDataFuture != null) {
        await businessDataFuture;
      }
    } else {
      // Still save the data even if no user data
      await localSaveFuture;
    }

    WayaNav.replaceNamed("/explore");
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
    Future.wait(tasks).catchError((_) {
      return <dynamic>[];
    });
  }

  // Extract business data loading logic
  Future<void> _loadBusinessData(
    dynamic profileRepo,
    String userId,
    dynamic setupVm,
    WayaSecureDataSource secureDataSource,
  ) async {
    try {
      final bizResponse = await profileRepo.getBusinessDataRepo(userId: userId);

      if (bizResponse.success) {
        final bizData = BusinessAccountData.fromJson(bizResponse.data["data"]);
        setupVm.state = setupVm.state.copyWith(business: bizData);
        await secureDataSource.saveBusinessId(bizData.businessId);
      }
    } catch (e) {
      debugPrint('Business data loading failed: $e');
    }
  }

  // Extract notification handling logic
  Future<void> _handleNotifications() async {
    final notificationVm = ref.read(notificationProvider.notifier);
    final notificationSettings = ref.read(
      notificationSettingsProvider.notifier,
    );

    // Send device token
    final result = await notificationVm.sendDeviceToken();
    if (result) {
      WayaLocalDataSource().saveDeviceToken(WayaValueHelper.createUid());
    }

    // Get notification settings and user notifications concurrently
    await Future.wait([
      notificationSettings.getSettings(NotificationSettingsController.instance),
      notificationVm.getUserNotifications(),
    ]);
  }

  Future<void> loginVerification({
    required String email,
    required String code,
    String? purpose,
  }) async {
    try {
      final authRepository = ref.read(authRepositoryProvider);
      final response = await authRepository.validate2Fa(
        email: email,
        code: code,
        purpose: purpose,
      );

      if (response.success) {
        await getUserInfo(data: response.data);
      } else {
        if (WayaNav.context.mounted) {
          WayaUtils.showModalSheet(
            WayaNav.context,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
      }
    } catch (_) {}
  }
}
