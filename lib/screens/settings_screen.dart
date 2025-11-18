import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Map<String, bool> _expandedSections = {};

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBackground : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkBackground : AppTheme.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: isDark
            ? BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.darkBackground, AppTheme.primaryColor],
                ),
              )
            : null,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSettingsCard(
              context,
              'Appearance',
              Icons.palette,
              () => _showAppearanceSettings(context, settings),
            ).animate().fadeIn(duration: AppTheme.normalDuration).slideY(
                  begin: -0.1,
                  end: 0,
                  duration: AppTheme.normalDuration,
                ),
            const SizedBox(height: 12),
            _buildSettingsCard(
              context,
              'Storage',
              Icons.storage,
              () => _showStorageSettings(context),
            ).animate()
                .fadeIn(duration: AppTheme.normalDuration, delay: 50.ms)
                .slideY(
                  begin: -0.1,
                  end: 0,
                  duration: AppTheme.normalDuration,
                ),
            const SizedBox(height: 12),
            _buildSettingsCard(
              context,
              'Accessibility',
              Icons.accessibility_new,
              () => _showAccessibilitySettings(context, settings),
            ).animate()
                .fadeIn(duration: AppTheme.normalDuration, delay: 100.ms)
                .slideY(
                  begin: -0.1,
                  end: 0,
                  duration: AppTheme.normalDuration,
                ),
            const SizedBox(height: 12),
            _buildSettingsCard(
              context,
              'Backup',
              Icons.backup,
              () => _showBackupSettings(context),
            ).animate()
                .fadeIn(duration: AppTheme.normalDuration, delay: 150.ms)
                .slideY(
                  begin: -0.1,
                  end: 0,
                  duration: AppTheme.normalDuration,
                ),
            const SizedBox(height: 12),
            _buildSettingsCard(
              context,
              'Privacy',
              Icons.privacy_tip,
              () => _showPrivacySettings(context),
            ).animate()
                .fadeIn(duration: AppTheme.normalDuration, delay: 200.ms)
                .slideY(
                  begin: -0.1,
                  end: 0,
                  duration: AppTheme.normalDuration,
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF1A1F3A).withOpacity(0.8)
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.white70,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAppearanceSettings(BuildContext context, SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Appearance',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text('Dark Mode'),
              value: settings.isDarkMode,
              onChanged: (value) {
                settings.setThemeMode(value);
              },
            ),
            ListTile(
              title: const Text('Accent Color'),
              trailing: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.accentColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStorageSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Storage',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            ListTile(
              title: const Text('Storage Location'),
              subtitle: const Text('Local'),
              trailing: const Icon(Icons.chevron_right),
            ),
            SwitchListTile(
              title: const Text('Cloud Sync'),
              subtitle: const Text('Not configured'),
              value: false,
              onChanged: (value) {},
            ),
          ],
        ),
      ),
    );
  }

  void _showAccessibilitySettings(
      BuildContext context, SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Accessibility',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text('Reduced Motion'),
              subtitle: const Text('Reduce non-essential animations'),
              value: settings.reducedMotion,
              onChanged: (value) {
                settings.setReducedMotion(value);
              },
            ),
            SwitchListTile(
              title: const Text('Large Tap Targets'),
              subtitle: const Text('Increase touch target size'),
              value: settings.largeTapTargets,
              onChanged: (value) {
                settings.setLargeTapTargets(value);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showBackupSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Backup',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            ListTile(
              title: const Text('Backup Schedule'),
              subtitle: const Text('Weekly'),
              trailing: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacySettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Privacy',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            ListTile(
              title: const Text('Privacy Policy'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                // Navigate to privacy policy
              },
            ),
          ],
        ),
      ),
    );
  }
}

