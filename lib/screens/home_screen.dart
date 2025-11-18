import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'dart:io';
import '../providers/shortcut_provider.dart';
import '../models/shortcut_key.dart';
import '../theme/app_theme.dart';
import '../widgets/shortcut_card.dart';
import '../widgets/animated_app_bar.dart';
import 'create_shortcut_screen.dart';
import 'image_lightbox_screen.dart';
import 'settings_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  
  const HomeScreen({super.key, this.onMenuTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ShortcutKey> _matchedShortcuts = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShortcutProvider>().loadShortcuts();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _clearScreen() async {
    if (_matchedShortcuts.isEmpty) return;

    // Haptic feedback
    await Haptics.vibrate(HapticsType.medium);

    // Animate clearing with fade out - remove all at once with animation
    setState(() {
      _matchedShortcuts.clear();
    });

    // Clear input
    _inputController.clear();
    
    // Scroll to top with animation
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        0,
        duration: AppTheme.normalDuration,
        curve: AppTheme.entranceCurve,
      );
    }
  }

  void _handleSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _matchedShortcuts.clear();
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    context.read<ShortcutProvider>().searchShortcuts(query).then((_) {
      final provider = context.read<ShortcutProvider>();
      setState(() {
        _matchedShortcuts.clear();
        if (provider.shortcuts.isNotEmpty) {
          _matchedShortcuts.addAll(provider.shortcuts);
          // Scroll to show the matched card
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: AppTheme.normalDuration,
                curve: AppTheme.entranceCurve,
              );
            }
          });
        }
      });
    });
  }

  void _openCreateScreen() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const CreateShortcutScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;

          var tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );

          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }

  void _openImageLightbox(ShortcutKey shortcut, int imageIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ImageLightboxScreen(
          shortcut: shortcut,
          initialIndex: imageIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShortcutProvider>();

    return Scaffold(
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: SafeArea(
          child: Column(
            children: [
              AnimatedAppBar(
                title: 'Shortcuts',
                onMenuTap: widget.onMenuTap,
                onClearTap: _clearScreen,
                onAddTap: _openCreateScreen,
                onSettingsTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
              ),
              Expanded(
                child: _buildContent(provider),
              ),
              _buildInputField(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ShortcutProvider provider) {
    if (provider.isLoading && _matchedShortcuts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_matchedShortcuts.isEmpty && !_isSearching) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.keyboard,
              size: 80,
              color: Colors.white.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Type a shortcut key to search',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _matchedShortcuts.length,
      itemBuilder: (context, index) {
        final shortcut = _matchedShortcuts[index];
        return _buildChatBubble(shortcut, index);
      },
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputController,
                decoration: InputDecoration(
                  hintText: 'Enter shortcut key...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    _handleSearch(value);
                  }
                },
                textInputAction: TextInputAction.search,
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: AppTheme.accentColor,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: () {
                  final value = _inputController.text;
                  if (value.isNotEmpty) {
                    _handleSearch(value);
                  }
                },
                borderRadius: BorderRadius.circular(24),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.send, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatBubble(ShortcutKey shortcut, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18).copyWith(
                  bottomRight: const Radius.circular(4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image if available
                  if (shortcut.images.isNotEmpty)
                    GestureDetector(
                      onTap: () => _openImageLightbox(shortcut, 0),
                      child: Hero(
                        tag: 'image_${shortcut.id}_${shortcut.images.first.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(shortcut.images.first.path),
                            width: double.infinity,
                            height: 150,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 150,
                              color: Colors.grey[300],
                              child: const Icon(Icons.error),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (shortcut.images.isNotEmpty) const SizedBox(height: 8),
                  
                  // Title and Shortcut Badge
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          shortcut.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          shortcut.shortcut,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  // Description
                  if (shortcut.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      shortcut.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  
                  // Tags
                  if (shortcut.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: shortcut.tags.take(3).map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Avatar
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.accentColor,
            child: const Icon(
              Icons.keyboard,
              size: 16,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    ).animate()
        .fadeIn(
          duration: AppTheme.normalDuration,
          delay: Duration(milliseconds: index * 50),
        )
        .slideX(
          begin: 0.2,
          end: 0,
          duration: AppTheme.normalDuration,
          delay: Duration(milliseconds: index * 50),
          curve: AppTheme.entranceCurve,
        );
  }
}

