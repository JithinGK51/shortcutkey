import 'package:flutter/material.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class HapticUtils {
  static Future<void> lightImpact(BuildContext? context) async {
    if (context != null) {
      final settings = Provider.of<SettingsProvider>(context, listen: false);
      if (settings.hapticsEnabled) {
        await Haptics.vibrate(HapticsType.light);
      }
    }
  }

  static Future<void> mediumImpact(BuildContext? context) async {
    if (context != null) {
      final settings = Provider.of<SettingsProvider>(context, listen: false);
      if (settings.hapticsEnabled) {
        await Haptics.vibrate(HapticsType.medium);
      }
    }
  }

  static Future<void> heavyImpact(BuildContext? context) async {
    if (context != null) {
      final settings = Provider.of<SettingsProvider>(context, listen: false);
      if (settings.hapticsEnabled) {
        await Haptics.vibrate(HapticsType.heavy);
      }
    }
  }

  static Future<void> selectionClick(BuildContext? context) async {
    if (context != null) {
      final settings = Provider.of<SettingsProvider>(context, listen: false);
      if (settings.hapticsEnabled) {
        await Haptics.vibrate(HapticsType.selection);
      }
    }
  }
}

