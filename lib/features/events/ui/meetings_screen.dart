import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/events/data/event.dart';
import 'package:gdgocms/features/events/data/fake_events.dart';
import 'package:gdgocms/features/events/ui/widgets/meeting_card.dart';

class MeetingsScreen extends StatelessWidget {
  const MeetingsScreen({super.key, this.events, this.meetings});

  final List<Event>? events;
  final List<Event>? meetings;

  @override
  Widget build(BuildContext context) {
    final upcomingEvents = events ?? fakeUpcomingEvents;
    final upcomingMeetings = meetings ?? fakeUpcomingMeetings;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        centerTitle: true,
        title: Text('Meeting', style: AppTextStyles.h3Variant),
        actions: const [
          IconButton(
            onPressed: null,
            tooltip: 'Thông báo (chưa triển khai)',
            icon: Icon(Icons.notifications),
          ),
        ],
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text('Upcoming Events', style: AppTextStyles.title1),
            const SizedBox(height: 16),
            if (upcomingEvents.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('Chưa có sự kiện sắp tới.'),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final event in upcomingEvents)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: SizedBox(
                            width: 132,
                            child: MeetingCard(event: event),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 32),
            Text('Upcoming Meetings', style: AppTextStyles.title1),
            const SizedBox(height: 16),
            if (upcomingMeetings.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('Chưa có cuộc họp sắp tới.'),
              ),
            for (final meeting in upcomingMeetings)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: MeetingCard(event: meeting, isMeeting: true),
              ),
            const Text(
              'Dữ liệu mẫu · Chưa kết nối Supabase',
              style: TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
