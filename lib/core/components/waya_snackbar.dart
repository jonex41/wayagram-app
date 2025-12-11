import 'package:flutter/material.dart';
import 'package:wayagram/core/service/snackbar_service.dart';
import 'package:wayagram/core/theme/waya_colors.dart';
import 'package:wayagram/core/theme/waya_textstyles.dart';
import 'package:wayagram/core/utils/waya_navigation.dart';
import 'package:another_flushbar/flushbar.dart';

class WayaSnackBar {
  WayaSnackBar._();

  static void showToast(
    String message, {
    bool showSuccess = false,
    String? buttonText,
    bool showAboveAll = false,
    VoidCallback? onPressed,
  }) {
    final context = WayaNav.navigatorKey.currentContext;
    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: WayaTextStyles.bodyBold.copyWith(color: WayaColors.white),
          ),
          margin: showAboveAll
              ? const EdgeInsets.only(top: 600, right: 0, left: 0)
              : null,
          duration: const Duration(seconds: 1),
          backgroundColor: showSuccess
              ? WayaColors.success700
              : WayaColors.primary,
          behavior: SnackBarBehavior.floating,
          action: buttonText != null
              ? SnackBarAction(
                  label: buttonText,
                  onPressed: onPressed ?? () {},
                  textColor: WayaColors.white,
                )
              : null,
        ),
      );
    }
  }

  static void setUpSnackBarUI() {
    final service = SnackbarService();

    service.registerCustomSnackbarConfig(
      variant: SnackbarType.success,
      config: SnackbarConfig(
        backgroundColor: WayaColors.customPrimary,
        textColor: WayaColors.white,
        borderRadius: 1.0,
        dismissDirection: DismissDirection.horizontal,
        margin: const EdgeInsets.only(bottom: 0, right: 0, left: 0),
        barBlur: 0.6,
        messageColor: WayaColors.white,
        isFloating: true,
        isDismissible: true,
      ),
    );

    service.registerCustomSnackbarConfig(
      variant: SnackbarType.failure,
      config: SnackbarConfig(
        backgroundColor: WayaColors.error,
        textColor: WayaColors.white,
        borderRadius: 1.0,
        dismissDirection: DismissDirection.horizontal,
        margin: const EdgeInsets.only(bottom: 0, right: 0, left: 0),
        barBlur: 0.6,
        messageColor: WayaColors.white,
        isFloating: true,
        isDismissible: true,
      ),
    );
  }

  /// Shows a toast above everything (including modal bottom sheets) using the app overlay.
  static void showToastAboveAll(
    String message, {
    Duration duration = const Duration(seconds: 2),
    bool showSuccess = false,
    String? buttonText,
    VoidCallback? onPressed,
  }) {
    final overlay = WayaNav.navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (context) {
        return Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          right: 16,
          child: Material(
            color: Colors.transparent,
            child: SafeArea(
              child: AnimatedOpacity(
                opacity: 1,
                duration: const Duration(milliseconds: 250),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: showSuccess
                        ? WayaColors.success700
                        : WayaColors.primary,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Expanded(
                        child: Text(
                          message,
                          style: WayaTextStyles.bodyBold.copyWith(
                            color: WayaColors.white,
                          ),
                        ),
                      ),
                      if (buttonText != null)
                        TextButton(
                          onPressed: () {
                            onPressed?.call();
                            // entry.remove();
                          },
                          child: Text(
                            buttonText,
                            style: WayaTextStyles.bodyBold.copyWith(
                              color: WayaColors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    Future.delayed(duration, () {
      try {
        entry.remove();
      } catch (_) {}
    });
  }

  static void showFlushToast(String message, {BuildContext? myContext}) {
    final context = myContext?? WayaNav.navigatorKey.currentContext;
    if (context != null) {
      Flushbar(
        message: message,
        duration: Duration(seconds: 3),
        margin: EdgeInsets.all(8),
        borderRadius: BorderRadius.circular(8),
        flushbarPosition: FlushbarPosition.TOP, // 👈 top placement
      )..show(context);
    }
  }
}
