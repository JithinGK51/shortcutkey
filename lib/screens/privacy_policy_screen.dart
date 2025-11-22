import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../utils/theme_utils.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accentColor = context.accentColor;
    final sections = _getSections();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share privacy policy
            },
            tooltip: 'Share',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              accentColor.withOpacity(0.05),
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header Section
            _buildHeader(context, accentColor)
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: -0.2, end: 0),
            
            const SizedBox(height: 24),
            
            // Sections with staggered animations
            ...sections.asMap().entries.map((entry) {
              final index = entry.key;
              final section = entry.value;
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: _buildAnimatedSection(
                      context,
                      section['title']!,
                      section['content']!,
                      section['icon'] as IconData,
                      accentColor,
                    ),
                  ),
                ),
              );
            }).toList(),
            
            const SizedBox(height: 24),
            
            // Footer
            _buildFooter(context)
                .animate()
                .fadeIn(duration: 400.ms, delay: 600.ms)
                .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.0, 1.0)),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getSections() {
    return [
      {
        'title': 'Introduction',
        'content': 'This Privacy Policy describes how we collect, use, and protect your information when you use our Keyboard Shortcuts Manager application.',
        'icon': Icons.info_outline,
      },
      {
        'title': 'Information We Collect',
        'content': 'We collect the following types of information:\n\n'
            '• Shortcut Data: All shortcut keys, titles, descriptions, images, links, and tags you create are stored locally on your device.\n\n'
            '• Usage Data: We may collect anonymous usage statistics to improve the app experience.\n\n'
            '• Device Information: Basic device information may be collected for app functionality.',
        'icon': Icons.collections_bookmark,
      },
      {
        'title': 'How We Use Your Information',
        'content': 'Your information is used to:\n\n'
            '• Provide and maintain the app service\n'
            '• Improve user experience\n'
            '• Analyze app usage patterns\n'
            '• Ensure app security and prevent fraud',
        'icon': Icons.settings,
      },
      {
        'title': 'Data Storage',
        'content': 'All your shortcut data is stored locally on your device. We do not transmit your personal shortcut information to external servers unless you explicitly choose to export or share your data.',
        'icon': Icons.storage,
      },
      {
        'title': 'Data Security',
        'content': 'We implement appropriate security measures to protect your data:\n\n'
            '• Local encryption for sensitive data\n'
            '• Secure file storage\n'
            '• Regular security updates\n'
            '• No unauthorized access to your data',
        'icon': Icons.security,
      },
      {
        'title': 'Third-Party Services',
        'content': 'Our app may use third-party services for:\n\n'
            '• Analytics (anonymous usage data)\n'
            '• Advertising (if applicable)\n'
            '• Cloud backup (optional, user-initiated)\n\n'
            'These services have their own privacy policies.',
        'icon': Icons.extension,
      },
      {
        'title': 'Your Rights',
        'content': 'You have the right to:\n\n'
            '• Access your data at any time\n'
            '• Export your data in various formats\n'
            '• Delete your data\n'
            '• Opt-out of data collection (where applicable)',
        'icon': Icons.gavel,
      },
      {
        'title': 'Children\'s Privacy',
        'content': 'Our app is not intended for children under 13. We do not knowingly collect personal information from children.',
        'icon': Icons.child_care,
      },
      {
        'title': 'Changes to This Policy',
        'content': 'We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new policy on this page and updating the "Last Updated" date.',
        'icon': Icons.update,
      },
      {
        'title': 'Contact Us',
        'content': 'If you have any questions about this Privacy Policy, please contact us at:\n\n'
            'Email: support@shortcutmanager.app\n'
            'Website: www.shortcutmanager.app',
        'icon': Icons.contact_mail,
      },
    ];
  }

  Widget _buildHeader(BuildContext context, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.privacy_tip,
              size: 48,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Privacy Policy',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your privacy matters to us',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedSection(
    BuildContext context,
    String title,
    String content,
    IconData icon,
    Color accentColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: accentColor,
                width: 4,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: accentColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.calendar_today,
            size: 20,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 8),
          Text(
            'Last Updated: ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

