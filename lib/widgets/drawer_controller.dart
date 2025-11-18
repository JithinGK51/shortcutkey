import 'package:flutter/material.dart';

// Controller for drawer state management
// Renamed to avoid conflict with Flutter's DrawerController
class CustomDrawerController {
  VoidCallback? _toggleCallback;
  VoidCallback? _closeCallback;

  void setCallbacks({
    required VoidCallback toggle,
    required VoidCallback close,
  }) {
    _toggleCallback = toggle;
    _closeCallback = close;
  }

  void toggle() {
    _toggleCallback?.call();
  }

  void close() {
    _closeCallback?.call();
  }
}

