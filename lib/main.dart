import 'dart:isolate';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:get_storage/get_storage.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/controller/preloader.dart';
import 'package:wayagram/core/helpers/deep_linking_listener.dart';
import 'package:wayagram/core/service/notification_service.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/theme/vm/theme_vm.dart';
import 'package:wayagram/features/general_settings/chat_settings/vm.dart';
import 'firebase_options.dart';
import 'config/environment.dart';

void main() async {
  await runMainApp();
}

Future<void> runMainApp() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  //? splash screen preserving the state until after initialization
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };

  // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  //* For errors outside of flutter...
  Isolate.current.addErrorListener(
    RawReceivePort((pair) async {
      final List<dynamic> errorAndStacktrace = pair;
      await FirebaseCrashlytics.instance.recordError(
        errorAndStacktrace.first,
        errorAndStacktrace.last,
        fatal: true,
      );
    }).sendPort,
  );

  //? Third, initialize everything that should be initialized.
  await GetStorage.init();
  await PushNotifications.init();
  WayaSnackBar.setUpSnackBarUI();

  FlutterNativeSplash.remove();

  VisibilityDetectorController.instance.updateInterval = const Duration(
    milliseconds: 50,
  );

  ChatSettingsNotifier.instance.reload();

  runApp(ProviderScope(child: DeepLinkListener(child: Wayagram())));
}

class Wayagram extends ConsumerStatefulWidget {
  const Wayagram({super.key});

  @override
  ConsumerState<Wayagram> createState() => _WayagramState();
}

class _WayagramState extends ConsumerState<Wayagram> {
  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    var size = MediaQuery.of(context).size;

    ScreenUtil.init(
      context,
      designSize: Size(size.width, size.height),
      minTextAdapt: true,
      splitScreenMode: true,
    );

    return MaterialApp(
      navigatorKey: WayaNav.navigatorKey,
      title: AppEnvironment.appName,
      theme: WayaTheme.lightTheme,
      darkTheme: WayaTheme.darkTheme,
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      routes: WayaAppRoutes.routes,
      onGenerateRoute: WayaAppRoutes.onGenerateRoute,
      builder: (context, child) => ValueListenableBuilder(
        valueListenable: WayaPreloaderController.instance.notifier,
        builder: (context, showPreloader, _) => Stack(
          children: [child!, if (showPreloader) WayaPreloaderOverlay()],
        ),
      ),
    );
  }
}
