import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../theme/app_theme.dart';
import '../screens/shortcut_list_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/export_import_screen.dart';
import '../providers/shortcut_provider.dart';
import '../models/shortcut_key.dart';
import '../widgets/shortcut_card.dart';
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
  final TextEditingController _searchController = TextEditingController();
  List<ShortcutKey> _filteredShortcuts = [];
  String _searchQuery = '';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadShortcuts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadShortcuts() {
    final provider = context.read<ShortcutProvider>();
    provider.loadShortcuts().then((_) {
      if (mounted) {
        _filterShortcuts();
      }
    });
  }

  void _filterShortcuts() {
    if (!mounted) return;
    
    final provider = context.read<ShortcutProvider>();
    final allShortcuts = List<ShortcutKey>.from(provider.shortcuts);
    
    // Sort alphabetically
    allShortcuts.sort((a, b) => a.title.compareTo(b.title));
    
    if (_searchQuery.isEmpty) {
      setState(() {
        _filteredShortcuts = allShortcuts;
      });
    } else {
      setState(() {
        _filteredShortcuts = allShortcuts
            .where((shortcut) =>
                shortcut.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                shortcut.shortcut.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();
      });
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _filterShortcuts();
  }

  @override
  Widget build(BuildContext context) {
    // Listen to provider changes to update shortcuts list
    final provider = context.watch<ShortcutProvider>();
    
    // Update filtered shortcuts when provider changes (but not during build)
    if (provider.shortcuts.length != _filteredShortcuts.length || 
        (_searchQuery.isEmpty && _filteredShortcuts.isEmpty && provider.shortcuts.isNotEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _filterShortcuts();
        }
      });
    }
    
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
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search shortcuts...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onChanged: _onSearchChanged,
              ),
            ),
            // Menu Buttons
            _buildMenuSection(context),
            // Shortcuts List
            Expanded(
              child: _buildShortcutsList(context),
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

  Widget _buildMenuSection(BuildContext context) {
    return Column(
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
        const Divider(color: Colors.white24, height: 1),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Shortcuts (A-Z)',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShortcutsList(BuildContext context) {
    if (_filteredShortcuts.isEmpty) {
      return Center(
        child: Text(
          _searchQuery.isEmpty ? 'No shortcuts yet' : 'No results found',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemCount: _filteredShortcuts.length,
      itemBuilder: (context, index) {
        final shortcut = _filteredShortcuts[index];
        return Card(
          color: Colors.white.withOpacity(0.1),
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: shortcut.images.isNotEmpty
                ? CircleAvatar(
                    backgroundImage: FileImage(File(shortcut.images.first.path)),
                    radius: 20,
                    onBackgroundImageError: (exception, stackTrace) {
                      // Handle error
                    },
                  )
                : const CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.keyboard, color: Colors.white, size: 20),
                  ),
            title: Text(
              shortcut.title,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            subtitle: Text(
              shortcut.shortcut,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            trailing: shortcut.favorite
                ? const Icon(Icons.favorite, color: Colors.red, size: 20)
                : null,
            onTap: () {
              close();
              // Navigate to shortcut details or use it
            },
          ),
        );
      },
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

