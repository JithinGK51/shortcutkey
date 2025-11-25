import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/settings_provider.dart';

class AnimatedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onMenuTap;
  final VoidCallback? onClearTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onAddTap;
  final Widget? searchChip;
  final bool isMenuOpen;

  const AnimatedAppBar({
    super.key,
    required this.title,
    this.onMenuTap,
    this.onClearTap,
    this.onSettingsTap,
    this.onAddTap,
    this.searchChip,
    this.isMenuOpen = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final accentColor = AppTheme.getAccentColor(settings.accentColorIndex);
    
    return AppBar(
      backgroundColor: AppTheme.primaryColor,
      elevation: 0,
      leading: IconButton(
        icon: AnimatedSwitcher(
          duration: AppTheme.normalDuration,
          transitionBuilder: (child, animation) {
            return RotationTransition(
              turns: animation,
              child: child,
            );
          },
          child: Icon(
            isMenuOpen ? Icons.close : Icons.menu,
            key: ValueKey(isMenuOpen),
            color: Colors.white,
          ),
        ),
        onPressed: onMenuTap,
      ),
      title: searchChip ?? Text(title),
      centerTitle: true,
      actions: [
        if (onClearTap != null)
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: onClearTap,
            tooltip: 'Clear',
          ),
        if (onSettingsTap != null)
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: onSettingsTap,
            tooltip: 'Settings',
          ),
        if (onAddTap != null)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Material(
              color: accentColor,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onAddTap,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.add, color: Colors.white),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

