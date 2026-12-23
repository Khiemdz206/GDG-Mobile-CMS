import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/events/data/event.dart';
import 'package:gdgocms/features/events/data/fake_events.dart';

class MeetingCard extends StatelessWidget {
  const MeetingCard({super.key, required this.event, this.isMeeting = false});

  final Event event;
  final bool isMeeting;

  @override
  Widget build(BuildContext context) {
    final data = event.toViewData();
    final start = event.startAt?.toLocal();
    final time = start == null
        ? event.timeLabel
        : DateFormat('dd/MM/yyyy · HH:mm').format(start);
    final location = event.location.isEmpty
        ? 'Chưa có địa điểm'
        : event.location;
    final isOnline = fakeOnlineEventIds.contains(event.id);
    final title = Text(
      data['title'] as String,
      style: isMeeting ? AppTextStyles.title2 : AppTextStyles.title3,
      textAlign: isMeeting ? TextAlign.start : TextAlign.center,
    );

    return Material(
      color: AppColors.white,
      elevation: isMeeting ? 2 : 0,
      shadowColor: AppColors.lightGrey,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isMeeting ? AppColors.grey : AppColors.primary),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.eventDetail, extra: data),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: isMeeting
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 5, right: 8),
                      child: Icon(Icons.circle, size: 5, color: AppColors.blue),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          title,
                          const SizedBox(height: 4),
                          Text(
                            '$location · $time',
                            style: AppTextStyles.subtitle2,
                          ),
                          const SizedBox(height: 8),
                          _Participants(count: event.participantCount),
                        ],
                      ),
                    ),
                    IconButton(
                      color: AppColors.primary,
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Chức năng tham gia cuộc họp chưa được triển khai.',
                          ),
                        ),
                      ),
                      tooltip: 'Tham gia cuộc họp (chưa triển khai)',
                      icon: const Icon(Icons.add_box_outlined, size: 22),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      isOnline
                          ? Icons.videocam_outlined
                          : Icons.forest_outlined,
                      color: AppColors.primary,
                      size: 36,
                    ),
                    const SizedBox(height: 8),
                    title,
                    const SizedBox(height: 4),
                    Text(
                      time,
                      style: AppTextStyles.subtitle2,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      location,
                      style: AppTextStyles.subtitle2,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isOnline ? 'Online' : 'Offline',
                      style: AppTextStyles.subtitle2,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Participants extends StatelessWidget {
  const _Participants({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final visibleCount = math.min(math.max(count, 0), 5);
    return Semantics(
      label: '$count người tham gia (dữ liệu mẫu)',
      child: ExcludeSemantics(
        child: Wrap(
          spacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var i = 0; i < visibleCount; i++)
              const CircleAvatar(
                radius: 10,
                backgroundColor: AppColors.lightGrey,
                backgroundImage: AssetImage('assets/images/user.png'),
              ),
            Text(
              count > visibleCount
                  ? '+${count - visibleCount}'
                  : '$count người',
              style: AppTextStyles.subtitle2,
            ),
          ],
        ),
      ),
    );
  }
}
