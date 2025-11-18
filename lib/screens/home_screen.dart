import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import '../providers/shortcut_provider.dart';
import '../models/shortcut_key.dart';
import '../theme/app_theme.dart';
import '../widgets/shortcut_card.dart';
import '../widgets/animated_app_bar.dart';
import 'create_shortcut_screen.dart';
import 'image_lightbox_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  
  const HomeScreen({super.key, this.onMenuTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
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
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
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
                onAddTap: _openCreateScreen,
                onSettingsTap: () {
                  // Navigate to settings
                },
                searchChip: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Search shortcuts...',
                      hintStyle: TextStyle(color: Colors.white70),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: _handleSearch,
                    onSubmitted: _handleSearch,
                  ),
                ),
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _matchedShortcuts.length,
      itemBuilder: (context, index) {
        final shortcut = _matchedShortcuts[index];
        return ShortcutCard(
          shortcut: shortcut,
          onImageTap: () => _openImageLightbox(shortcut, 0),
          onTap: () {
            // Show details or use shortcut
          },
        );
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
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: AppTheme.accentColor,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: () {
                  // Submit search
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
}

