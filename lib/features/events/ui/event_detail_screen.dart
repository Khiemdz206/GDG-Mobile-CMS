import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';

/// event_detail_screen.dart
/// Feature: Events
/// Màn chi tiết một sự kiện. Người làm tiếp: issue #6 (Meeting Information).

class EventDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const EventDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final String title = (data['title'] ?? '').toString();
    final String author = (data['author'] ?? '').toString();
    final String description = (data['description'] ?? '').toString();
    final String time = (data['time'] ?? '').toString();
    final int vote = data['vote'] is int
        ? data['vote'] as int
        : int.tryParse((data['vote'] ?? '0').toString()) ?? 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_drop_down_circle,
            color: Colors.black,
            size: 36,
          ),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFEAF4FF), Color(0xFFEFFAF2)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.h3.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Thông tin sự kiện',
                    style: AppTextStyles.subtitle2.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _DetailInfoBox(
                    icon: Icons.access_time_filled,
                    label: time,
                    iconColor: AppColors.blue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DetailInfoBox(
                    icon: Icons.person_outline,
                    label: author,
                    iconColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DetailInfoBox(
                    icon: Icons.thumb_up_alt_rounded,
                    label: '$vote vote',
                    iconColor: AppColors.yellow,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.description, color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Text(
                  'Mô tả chi tiết',
                  style: AppTextStyles.title1.copyWith(
                    color: Colors.black87,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              description,
              style: AppTextStyles.subtitle1.copyWith(
                fontSize: 16,
                color: Colors.black87,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: () => context.pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.favorite, color: Colors.white),
            label: Text(
              'Tham gia ngay',
              style: AppTextStyles.title2.copyWith(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailInfoBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;

  const _DetailInfoBox({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.subtitle2.copyWith(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
