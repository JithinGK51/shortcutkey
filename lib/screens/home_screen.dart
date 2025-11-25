import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import '../providers/shortcut_provider.dart';
import '../models/shortcut_key.dart';
import '../theme/app_theme.dart';
import '../utils/theme_utils.dart';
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

// Chat message model
class ChatMessage {
  final String query;
  final List<ShortcutKey> shortcuts;
  final DateTime timestamp;

  ChatMessage({
    required this.query,
    required this.shortcuts,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _chatMessages = [];
  bool _isSearching = false;
  String _currentSearchQuery = '';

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
    if (_chatMessages.isEmpty) return;

    // Haptic feedback
    await Haptics.vibrate(HapticsType.medium);

    // Animate clearing with fade out - remove all at once with animation
    setState(() {
      _chatMessages.clear();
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
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return;
    }

    // Store the query before clearing input
    _currentSearchQuery = trimmedQuery;
    
    // Clear input immediately
    _inputController.clear();

    // Add user message immediately
    setState(() {
      _isSearching = true;
    });

    // Optimize search - use async but don't wait unnecessarily
    context.read<ShortcutProvider>().searchShortcuts(trimmedQuery).then((_) {
      if (!mounted) return;
      
      final provider = context.read<ShortcutProvider>();
      setState(() {
        _isSearching = false;
        _currentSearchQuery = '';
        // Add new chat message with query and results
        final matchedShortcuts = provider.shortcuts.isNotEmpty
            ? List<ShortcutKey>.from(provider.shortcuts)
            : <ShortcutKey>[];
        
        _chatMessages.add(ChatMessage(
          query: trimmedQuery,
          shortcuts: matchedShortcuts,
        ));
      });

      // Show error message if search failed
      if (provider.hasError && provider.lastError != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.lastError!),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () {
                _handleSearch(trimmedQuery);
              },
            ),
            duration: const Duration(milliseconds: 100),
          ),
        );
      }

      // Scroll to show the new messages immediately (faster)
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200), // Faster scroll
          curve: Curves.easeOut,
        );
      }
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
    // Show error with retry button
    if (provider.hasError && provider.lastError != null && _chatMessages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.white.withOpacity(0.7),
              ),
              const SizedBox(height: 16),
              Text(
                provider.lastError!,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  provider.loadShortcuts(retry: true);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.isLoading && _chatMessages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_chatMessages.isEmpty && !_isSearching) {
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

    // Calculate total items count
    int totalItems = 0;
    for (var chatMessage in _chatMessages) {
      totalItems += 1; // User message
      if (chatMessage.shortcuts.isEmpty) {
        totalItems += 1; // No results message
      } else {
        totalItems += chatMessage.shortcuts.length; // Shortcut results
      }
    }
    // If searching, add user message + loading message
    if (_isSearching) {
      totalItems += 2; // User message + loading message
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        int currentIndex = 0;
        for (int i = 0; i < _chatMessages.length; i++) {
          final chatMessage = _chatMessages[i];
          
          // User query message
          if (currentIndex == index) {
            return _buildUserMessage(chatMessage.query, i * 20); // Reduced delay
          }
          currentIndex++;
          
          // Shortcut results or no results message
          if (chatMessage.shortcuts.isEmpty) {
            if (currentIndex == index) {
              return _buildNoResultsMessage(i * 20 + 10); // Reduced delay
            }
            currentIndex++;
          } else {
            for (int j = 0; j < chatMessage.shortcuts.length; j++) {
              if (currentIndex == index) {
                return _buildChatBubble(
                  chatMessage.shortcuts[j],
                  i * 20 + j * 10, // Reduced delay
                );
              }
              currentIndex++;
            }
          }
        }
        
        // If searching, show user message + loading message
        if (_isSearching) {
          if (currentIndex == index) {
            // Show the query that's being searched
            return _buildUserMessage(_currentSearchQuery, _chatMessages.length * 20); // Reduced delay
          }
          currentIndex++;
          if (currentIndex == index) {
            return _buildLoadingMessage();
          }
        }
        
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildUserMessage(String query, int delay) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.white.withOpacity(0.3),
            child: const Icon(
              Icons.person,
              size: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(18).copyWith(
                  bottomLeft: const Radius.circular(4),
                ),
              ),
              child: Text(
                query,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate()
        .fadeIn(
          duration: const Duration(milliseconds: 150), // Faster animation
          delay: Duration(milliseconds: delay),
        )
        .slideX(
          begin: -0.2,
          end: 0,
          duration: const Duration(milliseconds: 150), // Faster animation
          delay: Duration(milliseconds: delay),
          curve: Curves.easeOut,
        );
  }

  Widget _buildLoadingMessage() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18).copyWith(
                  bottomRight: const Radius.circular(4),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Searching...',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 16,
            backgroundColor: context.accentColor,
            child: const Icon(
              Icons.keyboard,
              size: 16,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsMessage(int delay) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18).copyWith(
                  bottomRight: const Radius.circular(4),
                ),
              ),
              child: const Text(
                'No shortcuts found',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 16,
            backgroundColor: context.accentColor,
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
          duration: const Duration(milliseconds: 150), // Faster animation
          delay: Duration(milliseconds: delay),
        )
        .slideX(
          begin: 0.2,
          end: 0,
          duration: const Duration(milliseconds: 150), // Faster animation
          delay: Duration(milliseconds: delay),
          curve: Curves.easeOut,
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
              color: context.accentColor,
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
                          color: context.accentColor,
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
                  
                  // Links
                  if (shortcut.links.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: shortcut.links.map((link) {
                        return InkWell(
                          onTap: () async {
                            final uri = Uri.tryParse(link);
                            if (uri != null && await canLaunchUrl(uri)) {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: context.accentColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: context.accentColor,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.link,
                                  size: 12,
                                  color: Colors.blue,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    link.length > 25
                                        ? '${link.substring(0, 25)}...'
                                        : link,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.blue,
                                      decoration: TextDecoration.underline,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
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
            backgroundColor: context.accentColor,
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
          duration: const Duration(milliseconds: 150), // Faster animation
          delay: Duration(milliseconds: index * 30), // Reduced delay between items
        )
        .slideX(
          begin: 0.2,
          end: 0,
          duration: const Duration(milliseconds: 150), // Faster animation
          delay: Duration(milliseconds: index * 30), // Reduced delay
          curve: Curves.easeOut,
        );
  }
}

