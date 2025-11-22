import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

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
                subtitle: const Text('Not configured'),
                trailing: Switch(
                  value: false,
                  onChanged: (value) {},
                ),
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
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // Navigate to privacy policy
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
}

