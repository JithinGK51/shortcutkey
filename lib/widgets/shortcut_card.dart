import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import '../models/shortcut_key.dart';
import '../theme/app_theme.dart';
import '../utils/theme_utils.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ShortcutCard extends StatelessWidget {
  final ShortcutKey shortcut;
  final VoidCallback? onTap;
  final VoidCallback? onImageTap;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;
  final VoidCallback? onUseTap;
  final bool showActions;

  const ShortcutCard({
    super.key,
    required this.shortcut,
    this.onTap,
    this.onImageTap,
    this.onFavoriteTap,
    this.onEditTap,
    this.onDeleteTap,
    this.onUseTap,
    this.showActions = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            if (shortcut.images.isNotEmpty)
              GestureDetector(
                onTap: onImageTap,
                child: Hero(
                  tag: 'image_${shortcut.id}_${shortcut.images.first.id}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: _buildImage(shortcut.images.first.path),
                  ),
                ),
              ),
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Shortcut Badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          shortcut.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.accentColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          shortcut.shortcut,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Description Excerpt
                  if (shortcut.description.isNotEmpty)
                    Text(
                      shortcut.description.length > 100
                          ? '${shortcut.description.substring(0, 100)}...'
                          : shortcut.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  
                  const SizedBox(height: 12),
                  
                  // Links
                  if (shortcut.links.isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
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
                              horizontal: 12,
                              vertical: 6,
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
                                  size: 14,
                                  color: Colors.blue,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    link.length > 30
                                        ? '${link.substring(0, 30)}...'
                                        : link,
                                    style: const TextStyle(
                                      fontSize: 12,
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
                    const SizedBox(height: 12),
                  ],
                  
                  // Tags
                  if (shortcut.tags.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      children: shortcut.tags.map((tag) {
                        return Chip(
                          label: Text(tag),
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                          labelStyle: const TextStyle(fontSize: 12),
                          padding: EdgeInsets.zero,
                        );
                      }).toList(),
                    ),
                  
                  // Action Buttons
                  if (showActions) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (onFavoriteTap != null)
                          IconButton(
                            icon: Icon(
                              shortcut.favorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: shortcut.favorite
                                  ? Colors.red
                                  : Colors.grey,
                            ),
                            onPressed: onFavoriteTap,
                          ),
                        if (onUseTap != null)
                          IconButton(
                            icon: const Icon(Icons.play_arrow),
                            onPressed: onUseTap,
                          ),
                        if (onEditTap != null)
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: onEditTap,
                          ),
                        if (onDeleteTap != null)
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: onDeleteTap,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: AppTheme.normalDuration).slideY(
          begin: 0.1,
          end: 0,
          duration: AppTheme.normalDuration,
          curve: AppTheme.entranceCurve,
        );
  }

  Widget _buildImage(String path) {
    if (path.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: path,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          height: 200,
          color: Colors.grey[300],
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => Container(
          height: 200,
          color: Colors.grey[300],
          child: const Icon(Icons.error),
        ),
      );
    } else {
      return Image.file(
        File(path),
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: 200,
          color: Colors.grey[300],
          child: const Icon(Icons.error),
        ),
      );
    }
  }
}

