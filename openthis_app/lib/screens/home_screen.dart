import 'package:flutter/material.dart';
import '../core/colors/colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'writing_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and notification icon
              _buildHeader(theme),
              
              const SizedBox(height: 24),
              
              // Main content cards
              Expanded(
                child: ListView(
                  children: [
                    // Anniversary card
                    _buildFeatureCard(
                      context: context,
                      theme: theme,
                      title: '纪念日',
                      subtitle: '写给你们的纪念日',
                      backgroundColor: AppColors.white,
                      path: 'assets/images/rabbit_writing.png',
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Gratitude card
                    _buildFeatureCard(
                      context: context,
                      theme: theme,
                      title: '感谢',
                      subtitle: '表达你的感谢',
                      backgroundColor: AppColors.white,
                      path: 'assets/images/rabbit_pencil.png',
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // No specific theme card
                    _buildFeatureCard(
                      context: context,
                      theme: theme,
                      title: '无特定主题',
                      subtitle: '表达你的感谢',
                      backgroundColor: AppColors.white,
                      path: 'assets/images/rabbit_writing.png',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header with OpenThis title and notification bell
  Widget _buildHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // OpenThis logo/title
        SvgPicture.asset(
          'assets/icons/logo.svg',
          width: 32,
          height: 32,
        ),
        
        // Notification bell icon
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surface,
          ),
          child: SvgPicture.asset(
            'assets/icons/notification.svg',
            width: 24,
            height: 24,
          ),
        ),
      ],
    );
  }

  // Feature card builder
  Widget _buildFeatureCard({
    required BuildContext context,
    required ThemeData theme,
    required String title,
    required String subtitle,
    required Color backgroundColor,
    required String path,
  }) {
    return GestureDetector(
      onTap: () => _navigateToWriting(context, title),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            // Text content
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Illustration
            Expanded(
              flex: 1,
              child: Image.asset(
                path,
                fit: BoxFit.contain,
                width: 100,
              ),
            )
          ],
        ),
      ),
    );
  }

  // Navigate to writing screen
  void _navigateToWriting(BuildContext context, String category) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WritingScreen(
          initialTitle: _getInitialTitle(category),
        ),
      ),
    );
    
    // Handle the result if needed
    if (result != null && result is Map<String, String>) {
      // You can process the saved content here
      print('Saved: ${result['title']} - ${result['content']}');
    }
  }

  // Get initial title based on category
  String _getInitialTitle(String category) {
    switch (category) {
      case '纪念日':
        return 'Dear 我们的纪念日...';
      case '感谢':
        return 'Dear 感谢的人...';
      case '无特定主题':
        return 'Dear...';
      default:
        return 'Dear...';
    }
  }
}