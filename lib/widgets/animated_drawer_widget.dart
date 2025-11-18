import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../screens/shortcut_list_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/export_import_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'custom_animated_drawer.dart';
import 'drawer_controller.dart';

class AnimatedDrawerWidget extends StatefulWidget {
  final Widget child;
  final CustomDrawerController? drawerController;

  const AnimatedDrawerWidget({
    super.key,
    required this.child,
    this.drawerController,
  });

  @override
  State<AnimatedDrawerWidget> createState() => _AnimatedDrawerWidgetState();
}

class _AnimatedDrawerWidgetState extends State<AnimatedDrawerWidget> {
  final GlobalKey<CustomAnimatedDrawerState> _drawerKey = GlobalKey();

  void toggle() {
    _drawerKey.currentState?.toggle();
  }

  void close() {
    _drawerKey.currentState?.close();
  }

  @override
  void initState() {
    super.initState();
    if (widget.drawerController != null) {
      widget.drawerController!.setCallbacks(
        toggle: toggle,
        close: close,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomAnimatedDrawer(
      key: _drawerKey,
      drawer: _buildDrawerContent(context),
      child: widget.child,
    );
  }

  Widget _buildDrawerContent(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.darkBackground, AppTheme.primaryColor],
        ),
      ),
      child: SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Menu',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                _buildMenuItem(
                  context,
                  icon: Icons.favorite,
                  title: 'Favorites',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ShortcutListScreen(
                          favoritesOnly: true,
                        ),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.list,
                  title: 'All Shortcuts',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ShortcutListScreen(),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.import_export,
                  title: 'Export/Import',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ExportImportScreen(),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.settings,
                  title: 'Settings',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.privacy_tip,
                  title: 'Privacy',
                  onTap: () {
                    // Navigate to privacy
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.info,
                  title: 'About',
                  onTap: () {
                    // Navigate to about
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.help,
                  title: 'How to Use',
                  onTap: () {
                    // Navigate to help
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Version 1.0.0',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      onTap: () {
        close();
        onTap();
      },
    ).animate().fadeIn(duration: AppTheme.fastDuration).slideX(
          begin: -0.1,
          end: 0,
          duration: AppTheme.normalDuration,
        );
  }
}

