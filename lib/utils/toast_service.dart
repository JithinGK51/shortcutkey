import 'package:flutter/material.dart';
import '../widgets/toast_notification.dart';

class ToastService {
  static OverlayEntry? _overlayEntry;
  static bool _isShowing = false;

  static void show(
    BuildContext context, {
    required String message,
    ToastType type = ToastType.info,
    Duration duration = const Duration(milliseconds: 300),
    VoidCallback? onTap,
  }) {
    // Remove existing toast if any
    hide();

    if (!context.mounted) return;

    _isShowing = true;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: ToastNotification(
          message: message,
          type: type,
          duration: duration,
          onTap: () {
            hide();
            onTap?.call();
          },
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);

    // Auto hide after duration
    Future.delayed(duration, () {
      hide();
    });
  }

  static void showSuccess(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(milliseconds: 300),
    VoidCallback? onTap,
  }) {
    show(
      context,
      message: message,
      type: ToastType.success,
      duration: duration,
      onTap: onTap,
    );
  }

  static void showError(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(milliseconds: 300),
    VoidCallback? onTap,
  }) {
    show(
      context,
      message: message,
      type: ToastType.error,
      duration: duration,
      onTap: onTap,
    );
  }

  static void showInfo(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(milliseconds: 300),
    VoidCallback? onTap,
  }) {
    show(
      context,
      message: message,
      type: ToastType.info,
      duration: duration,
      onTap: onTap,
    );
  }

  static void showWarning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(milliseconds: 300),
    VoidCallback? onTap,
  }) {
    show(
      context,
      message: message,
      type: ToastType.warning,
      duration: duration,
      onTap: onTap,
    );
  }

  static void hide() {
    if (_isShowing && _overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;
      _isShowing = false;
    }
  }
}

