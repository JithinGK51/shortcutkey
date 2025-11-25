import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../theme/app_theme.dart';
import '../utils/theme_utils.dart';
import '../screens/shortcut_list_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/export_import_screen.dart';
import '../screens/create_shortcut_screen.dart';
import '../providers/shortcut_provider.dart';
import '../models/shortcut_key.dart';
import '../widgets/shortcut_card.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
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
    // Use allShortcuts instead of shortcuts to get all shortcuts by default
    final allShortcuts = List<ShortcutKey>.from(provider.allShortcuts);
    
    // Sort alphabetically by shortcut_key only
    allShortcuts.sort((a, b) => a.shortcut.compareTo(b.shortcut));
    
    List<ShortcutKey> newFiltered;
    if (_searchQuery.isEmpty) {
      // Show all shortcuts when no search query
      newFiltered = allShortcuts;
    } else {
      newFiltered = allShortcuts
          .where((shortcut) =>
              shortcut.shortcut.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              shortcut.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
      // Re-sort filtered results by shortcut_key
      newFiltered.sort((a, b) => a.shortcut.compareTo(b.shortcut));
    }
    
    // Always update to ensure shortcuts are displayed
    setState(() {
      _filteredShortcuts = newFiltered;
    });
  }

  bool _listsEqual(List<ShortcutKey> list1, List<ShortcutKey> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i].id != list2[i].id) return false;
    }
    return true;
  }

  void _onSearchChanged(String query) {
    final trimmedQuery = query.trim();
    setState(() {
      _searchQuery = trimmedQuery;
    });
    // Immediate filter for better UX
    _filterShortcuts();
  }

  @override
  Widget build(BuildContext context) {
    // Listen to provider changes to update shortcuts list
    final provider = context.watch<ShortcutProvider>();
    
    // Update when shortcuts list changes - use allShortcuts to ensure all are shown
    if (provider.allShortcuts.length != _filteredShortcuts.length || 
        (_searchQuery.isEmpty && _filteredShortcuts.isEmpty && provider.allShortcuts.isNotEmpty)) {
      // Update shortcuts list when provider changes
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
        child: Material(
          color: Colors.transparent,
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
              // Convex Buttons Section
              _buildConvexButtons(context),
              const SizedBox(height: 8),
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search by shortcut key...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white70),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onChanged: _onSearchChanged,
                onSubmitted: _onSearchChanged,
              ),
            ),
            // Shortcuts List Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Shortcuts (A-Z by Key)',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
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
      ),
    );
  }

  Widget _buildConvexButtons(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildConvexButton(
            context,
            icon: Icons.favorite,
            label: 'Favorites',
            onTap: () {
              close();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ShortcutListScreen(
                    favoritesOnly: true,
                  ),
                ),
              );
            },
          ),
          _buildConvexButton(
            context,
            icon: Icons.settings,
            label: 'Settings',
            onTap: () {
              close();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
          _buildConvexButton(
            context,
            icon: Icons.add,
            label: 'Create',
            onTap: () {
              close();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CreateShortcutScreen(),
                ),
              );
            },
          ),
          _buildConvexButton(
            context,
            icon: Icons.list,
            label: 'List',
            onTap: () {
              close();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ShortcutListScreen(),
                ),
              );
            },
          ),
          _buildConvexButton(
            context,
            icon: Icons.import_export,
            label: 'Export',
            onTap: () {
              close();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ExportImportScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildConvexButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final accentColor = context.accentColor;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.3),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accentColor.withOpacity(0.5),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: accentColor,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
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
        final accentColor = context.accentColor;
        return Card(
          color: Colors.white.withOpacity(0.1),
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: accentColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: ListTile(
            leading: shortcut.images.isNotEmpty
                ? CircleAvatar(
                    backgroundImage: FileImage(File(shortcut.images.first.path)),
                    radius: 20,
                    onBackgroundImageError: (exception, stackTrace) {
                      // Handle error
                    },
                  )
                : CircleAvatar(
                    backgroundColor: context.accentColor.withOpacity(0.3),
                    child: Icon(
                      Icons.keyboard,
                      color: context.accentColor,
                      size: 20,
                    ),
                  ),
            title: Text(
              shortcut.shortcut,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              shortcut.title,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: GestureDetector(
              onTap: () async {
                // Toggle favorite
                await Haptics.vibrate(HapticsType.light);
                await context.read<ShortcutProvider>().toggleFavorite(shortcut.id);
                // Refresh the filtered list (provider already reloads shortcuts)
                if (mounted) {
                  _filterShortcuts();
                }
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: shortcut.favorite
                      ? context.accentColor.withOpacity(0.2)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  shortcut.favorite ? Icons.favorite : Icons.favorite_border,
                  color: shortcut.favorite
                      ? context.accentColor
                      : Colors.white70,
                  size: 24,
                ),
              ),
            ),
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

