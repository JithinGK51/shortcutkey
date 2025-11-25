import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/settings_provider.dart';

extension ThemeUtils on BuildContext {
  /// Get the current accent color from settings
  Color get accentColor {
    final settings = watch<SettingsProvider>();
    return AppTheme.getAccentColor(settings.accentColorIndex);
  }
}

