import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'dart:io';
import '../providers/shortcut_provider.dart';
import '../models/shortcut_key.dart';
import '../theme/app_theme.dart';
import '../widgets/shortcut_card.dart';
import 'create_shortcut_screen.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class ShortcutListScreen extends StatefulWidget {
  final bool favoritesOnly;

  const ShortcutListScreen({super.key, this.favoritesOnly = false});

  @override
  State<ShortcutListScreen> createState() => _ShortcutListScreenState();
}

class _ShortcutListScreenState extends State<ShortcutListScreen> {
  bool _isGridView = false;
  String _sortBy = 'alphabet';
  final Map<String, bool> _expandedSections = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShortcutProvider>().loadShortcuts(
            favoritesOnly: widget.favoritesOnly,
          );
    });
  }

  List<ShortcutKey> _getSortedShortcuts(List<ShortcutKey> shortcuts) {
    final sorted = List<ShortcutKey>.from(shortcuts);
    switch (_sortBy) {
      case 'alphabet':
        sorted.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'special':
        sorted.sort((a, b) => a.shortcut.compareTo(b.shortcut));
        break;
      case 'numbers':
        sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShortcutProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.favoritesOnly ? 'Favorites' : 'All Shortcuts'),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Sort Tabs
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSortTab('alphabet', 'A-Z'),
                _buildSortTab('special', 'Special'),
                _buildSortTab('numbers', 'Numbers'),
              ],
            ),
          ),
          // List/Grid View
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.shortcuts.isEmpty
                    ? const Center(child: Text('No shortcuts found'))
                    : _isGridView
                        ? _buildGridView(provider.shortcuts)
                        : _buildListView(provider.shortcuts),
          ),
        ],
      ),
    );
  }

  Widget _buildSortTab(String value, String label) {
    final isSelected = _sortBy == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _sortBy = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildListView(List<ShortcutKey> shortcuts) {
    final sorted = _getSortedShortcuts(shortcuts);
    return AnimationLimiter(
      child: ListView.builder(
        itemCount: sorted.length,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: AppTheme.normalDuration,
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: ShortcutCard(
                  shortcut: sorted[index],
                  showActions: true,
                  onFavoriteTap: () async {
                    await Haptics.vibrate(HapticsType.light);
                    context.read<ShortcutProvider>().toggleFavorite(
                          sorted[index].id,
                        );
                  },
                  onEditTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => CreateShortcutScreen(
                          existingShortcut: sorted[index],
                        ),
                      ),
                    );
                  },
                  onDeleteTap: () {
                    _showDeleteDialog(sorted[index]);
                  },
                  onUseTap: () {
                    // Use shortcut
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGridView(List<ShortcutKey> shortcuts) {
    final sorted = _getSortedShortcuts(shortcuts);
    return AnimationLimiter(
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.75,
        ),
        padding: const EdgeInsets.all(8),
        itemCount: sorted.length,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: AppTheme.normalDuration,
            columnCount: 2,
            child: ScaleAnimation(
              child: FadeInAnimation(
                child: Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: sorted[index].images.isNotEmpty
                            ? Image.file(
                                File(sorted[index].images.first.path),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.error),
                                ),
                              )
                            : Container(
                                color: Colors.grey[300],
                                child: const Icon(Icons.image),
                              ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sorted[index].title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              sorted[index].shortcut,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDeleteDialog(ShortcutKey shortcut) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Shortcut'),
        content: Text('Are you sure you want to delete "${shortcut.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ShortcutProvider>().deleteShortcut(shortcut.id);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Shortcut deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

