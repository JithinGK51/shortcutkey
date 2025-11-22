import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/theme_utils.dart';
import 'privacy_policy_screen.dart';
import 'about_screen.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _buildSection(
            'Appearance',
            [
              ListTile(
                title: const Text('Theme Mode'),
                subtitle: Text(_getThemeModeLabel(settings.themeMode)),
                trailing: PopupMenuButton<ThemeMode>(
                  icon: Icon(
                    _getThemeModeIcon(settings.themeMode),
                    color: context.accentColor,
                  ),
                  onSelected: (ThemeMode mode) {
                    settings.setThemeMode(mode);
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<ThemeMode>(
                      value: ThemeMode.light,
                      child: const Row(
                        children: [
                          Icon(Icons.light_mode, size: 20),
                          SizedBox(width: 12),
                          Text('Light'),
                        ],
                      ),
                    ),
                    PopupMenuItem<ThemeMode>(
                      value: ThemeMode.dark,
                      child: const Row(
                        children: [
                          Icon(Icons.dark_mode, size: 20),
                          SizedBox(width: 12),
                          Text('Dark'),
                        ],
                      ),
                    ),
                    PopupMenuItem<ThemeMode>(
                      value: ThemeMode.system,
                      child: const Row(
                        children: [
                          Icon(Icons.brightness_auto, size: 20),
                          SizedBox(width: 12),
                          Text('System'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                title: const Text('Accent Color'),
                subtitle: Text(
                  AppTheme.accentColors[settings.accentColorIndex].name,
                  style: TextStyle(
                    color: AppTheme.accentColors[settings.accentColorIndex].color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.getAccentColor(settings.accentColorIndex),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.grey.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                ),
                onTap: () {
                  _showAccentColorPicker(context, settings);
                },
              ),
            ],
          ),
          _buildSection(
            'Storage',
            [
              ListTile(
                title: const Text('Storage Location'),
                subtitle: const Text('Local'),
                trailing: const Icon(Icons.chevron_right),
              ),
              ListTile(
                title: const Text('Cloud Sync'),
                subtitle: const Text('Coming Soon'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Soon',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cloud Sync feature coming soon!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
          _buildSection(
            'Accessibility',
            [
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
          _buildSection(
            'Backup',
            [
              ListTile(
                title: const Text('Backup Schedule'),
                subtitle: const Text('Weekly'),
                trailing: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          _buildSection(
            'Privacy',
            [
              ListTile(
                title: const Text('Privacy Policy'),
                subtitle: const Text('View our privacy policy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          _buildSection(
            'About',
            [
              ListTile(
                title: const Text('About'),
                subtitle: const Text('App information and features'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AboutScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    final isExpanded = _expandedSections[title] ?? false;
    return Card(
      margin: const EdgeInsets.all(8),
      child: ExpansionTile(
        title: Text(title),
        initiallyExpanded: isExpanded,
        onExpansionChanged: (expanded) {
          setState(() {
            _expandedSections[title] = expanded;
          });
        },
        children: children,
      ),
    );
  }

  void _showAccentColorPicker(BuildContext context, SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose Accent Color',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 2.5,
              ),
              itemCount: AppTheme.accentColors.length,
              itemBuilder: (context, index) {
                final colorOption = AppTheme.accentColors[index];
                final isSelected = settings.accentColorIndex == index;
                return InkWell(
                  onTap: () {
                    settings.setAccentColorIndex(index);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Accent color changed to ${colorOption.name}'),
                        duration: const Duration(seconds: 1),
                        backgroundColor: colorOption.color,
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorOption.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? colorOption.color
                            : Colors.grey.withOpacity(0.3),
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: colorOption.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                colorOption.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? colorOption.color
                                      : Colors.black87,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                colorOption.description,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: colorOption.color,
                            size: 24,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'Follow System';
    }
  }

  IconData _getThemeModeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.brightness_auto;
    }
  }
}

