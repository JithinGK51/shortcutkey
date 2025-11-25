import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

enum ToastType {
  success,
  error,
  info,
  warning,
}

class ToastNotification extends StatelessWidget {
  final String message;
  final ToastType type;
  final Duration duration;
  final VoidCallback? onTap;

  const ToastNotification({
    super.key,
    required this.message,
    this.type = ToastType.info,
    this.duration = const Duration(milliseconds: 300),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();
    
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: colors['background'],
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: colors['shadow'] ?? Colors.black.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    spreadRadius: 0,
                  ),
                ],
                border: Border.all(
                  color: colors['border'] ?? Colors.transparent,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colors['iconBackground'],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getIcon(),
                      color: colors['icon'],
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      message,
                      style: TextStyle(
                        color: colors['text'],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    )
        .animate()
        .slideY(
          begin: 1.0,
          end: 0.0,
          duration: 150.ms,
          curve: Curves.easeOutCubic,
        )
        .fadeIn(duration: 150.ms)
        .then()
        .fadeOut(
          delay: duration - 100.ms,
          duration: 100.ms,
        )
        .slideY(
          begin: 0.0,
          end: 0.3,
          delay: duration - 100.ms,
          duration: 100.ms,
          curve: Curves.easeIn,
        );
  }

  IconData _getIcon() {
    switch (type) {
      case ToastType.success:
        return Icons.check_circle;
      case ToastType.error:
        return Icons.error;
      case ToastType.warning:
        return Icons.warning;
      case ToastType.info:
        return Icons.info;
    }
  }

  Map<String, Color> _getColors() {
    switch (type) {
      case ToastType.success:
        return {
          'background': const Color(0xFF10B981),
          'text': Colors.white,
          'icon': Colors.white,
          'iconBackground': Colors.white.withOpacity(0.2),
          'border': Colors.white.withOpacity(0.2),
          'shadow': const Color(0xFF10B981).withOpacity(0.3),
        };
      case ToastType.error:
        return {
          'background': const Color(0xFFEF4444),
          'text': Colors.white,
          'icon': Colors.white,
          'iconBackground': Colors.white.withOpacity(0.2),
          'border': Colors.white.withOpacity(0.2),
          'shadow': const Color(0xFFEF4444).withOpacity(0.3),
        };
      case ToastType.warning:
        return {
          'background': const Color(0xFFF59E0B),
          'text': Colors.white,
          'icon': Colors.white,
          'iconBackground': Colors.white.withOpacity(0.2),
          'border': Colors.white.withOpacity(0.2),
          'shadow': const Color(0xFFF59E0B).withOpacity(0.3),
        };
      case ToastType.info:
        return {
          'background': AppTheme.primaryColor,
          'text': Colors.white,
          'icon': Colors.white,
          'iconBackground': Colors.white.withOpacity(0.2),
          'border': Colors.white.withOpacity(0.2),
          'shadow': AppTheme.primaryColor.withOpacity(0.3),
        };
    }
  }
}

