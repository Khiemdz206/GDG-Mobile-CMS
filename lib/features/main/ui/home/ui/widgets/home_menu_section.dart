import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';

/// Khối 5 nút điều hướng nhanh ở trang chủ theo thiết kế Figma.
class HomeMenuSection extends StatelessWidget {
  const HomeMenuSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _HomeMenuBanner(
          backgroundColor: Color.alphaBlend(
            AppColors.yellow.withValues(alpha: 0.22),
            AppColors.white,
          ),
          leading: Image.asset(
            'assets/images/calender.png',
            width: 38,
            height: 38,
          ),
          title: 'Events',
          subtitle: 'Updating next events, meetings,...',
          onTap: () => context.push(AppRoutes.events),
        ),
        const SizedBox(height: 14),
        _HomeMenuBanner(
          backgroundColor: Color.alphaBlend(
            AppColors.blue.withValues(alpha: 0.18),
            AppColors.white,
          ),
          leading: Image.asset(
            'assets/images/teamwork.png',
            width: 38,
            height: 38,
          ),
          title: 'Teammates',
          subtitle: 'Missing teammates to join contests? Here they are',
          onTap: () => context.push(AppRoutes.explore),
        ),
        const SizedBox(height: 14),
        _HomeMenuBanner(
          backgroundColor: Color.alphaBlend(
            AppColors.primary.withValues(alpha: 0.18),
            AppColors.white,
          ),
          leading: Image.asset(
            'assets/images/podium.png',
            width: 38,
            height: 38,
          ),
          title: 'Leaderboards',
          subtitle: 'See the current top rankings of the leaderboard',
          onTap: () => context.push(AppRoutes.leaderboards),
        ),
        const SizedBox(height: 14),
        _HomeMenuBanner(
          backgroundColor: Color.alphaBlend(
            AppColors.red.withValues(alpha: 0.18),
            AppColors.white,
          ),
          leading: Image.asset(
            'assets/images/setting.png',
            width: 38,
            height: 38,
          ),
          title: 'Tools',
          subtitle: "See GDGoC-HUST's other products",
          onTap: () => context.push(AppRoutes.tools),
        ),
        const SizedBox(height: 14),
        _HomeMenuBanner(
          backgroundColor: Color.alphaBlend(
            AppColors.lightGrey.withValues(alpha: 0.55),
            AppColors.white,
          ),
          leading: const Icon(Icons.settings, size: 38, color: AppColors.grey),
          title: 'Settings',
          subtitle: 'Language, themes, bugs, about us,...',
          onTap: () => context.push(AppRoutes.settings),
        ),
      ],
    );
  }
}

class _HomeMenuBanner extends StatelessWidget {
  const _HomeMenuBanner({
    required this.backgroundColor,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color backgroundColor;
  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.title2.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: AppTextStyles.subtitle2.copyWith(
                          color: Colors.black87,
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
  }
}
