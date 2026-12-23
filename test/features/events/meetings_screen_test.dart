import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/features/events/data/event.dart';
import 'package:gdgocms/features/events/data/fake_events.dart';
import 'package:gdgocms/features/events/ui/event_detail_screen.dart';
import 'package:gdgocms/features/events/ui/meetings_screen.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('dữ liệu mẫu chia sự kiện và cuộc họp, không trùng hay thiếu mục', () {
    final eventIds = fakeUpcomingEvents.map((event) => event.id).toSet();
    final meetingIds = fakeUpcomingMeetings.map((event) => event.id).toSet();
    expect(eventIds.intersection(meetingIds), isEmpty);
    expect(
      eventIds.union(meetingIds),
      fakeEvents.map((event) => event.id).toSet(),
    );
    expect(meetingIds, containsAll(fakeMeetingIds));
    expect(
      fakeEvents.map((event) => event.id),
      containsAll(fakeOnlineEventIds),
    );
  });

  Future<void> openMeetings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = AppRouter.createRouter(initialLocation: AppRoutes.events);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  testWidgets('/events hiển thị hai nhóm và cuộn ngang sự kiện', (
    tester,
  ) async {
    await openMeetings(tester);
    expect(find.byType(MeetingsScreen), findsOneWidget);
    expect(find.text('Upcoming Events'), findsOneWidget);
    expect(find.text('Upcoming Meetings'), findsOneWidget);
    expect(find.text('Flutter Workshop').hitTestable(), findsOneWidget);
    expect(find.text('Offline'), findsWidgets);
    expect(find.text('Online'), findsOneWidget);

    final horizontal = find.byWidgetPredicate(
      (widget) =>
          widget is SingleChildScrollView &&
          widget.scrollDirection == Axis.horizontal,
    );
    await tester.drag(horizontal, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Bonding Noel').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bấm sự kiện mở đúng dữ liệu Meeting Information', (
    tester,
  ) async {
    await openMeetings(tester);
    await tester.tap(find.text('Flutter Workshop'));
    await tester.pumpAndSettle();
    final detail = tester.widget<EventDetailScreen>(
      find.byType(EventDetailScreen),
    );
    expect(detail.data, fakeUpcomingEvents.first.toViewData());
  });

  testWidgets('bấm cuộc họp mở chi tiết, quay lại giữ được danh sách', (
    tester,
  ) async {
    await openMeetings(tester);
    await tester.ensureVisible(find.text('Họp team Mobile'));
    await tester.tap(find.text('Họp team Mobile'));
    await tester.pumpAndSettle();
    final detail = tester.widget<EventDetailScreen>(
      find.byType(EventDetailScreen),
    );
    expect(detail.data, fakeUpcomingMeetings.first.toViewData());
    await tester.tap(find.bySemanticsLabel('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(MeetingsScreen), findsOneWidget);
  });

  testWidgets('nút + mở đúng cuộc họp, có thể huỷ và không lưu sau khi đóng', (
    tester,
  ) async {
    await openMeetings(tester);
    final join = find.byTooltip('Tham gia cuộc họp').first;
    await tester.ensureVisible(join);
    await tester.pumpAndSettle();
    await tester.tap(join);
    await tester.pumpAndSettle();
    expect(find.text('Developer Meeting'), findsOneWidget);
    expect(find.text('9 người tham gia'), findsOneWidget);
    await tester.tap(find.byTooltip('Huỷ tham gia'));
    await tester.pumpAndSettle();
    expect(find.text('8 người tham gia'), findsOneWidget);
    await tester.tap(find.byTooltip('Tham gia'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Đóng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Họp team Mobile'));
    await tester.pumpAndSettle();
    expect(find.text('8 người tham gia'), findsOneWidget);
  });

  testWidgets('danh sách rỗng có hướng dẫn cho từng nhóm', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MeetingsScreen(events: [], meetings: []),
      ),
    );
    expect(find.text('Chưa có sự kiện sắp tới.'), findsOneWidget);
    expect(find.text('Chưa có cuộc họp sắp tới.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('màn nhỏ và chữ lớn không tràn, thiếu lịch/địa điểm có nhãn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const unscheduled = Event(
      id: 'unscheduled',
      title: '',
      description: '',
      location: '',
      startAt: null,
      authorName: '',
      participantCount: 0,
    );
    const longContent = Event(
      id: 'long-content',
      title: 'Tech Talk: Flutter và Supabase cho ứng dụng của câu lạc bộ',
      description: '',
      location: 'Thư viện Tạ Quang Bửu, tầng 5, khu tự học dành cho sinh viên',
      startAt: null,
      authorName: '',
      participantCount: 0,
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const MeetingsScreen(
          events: [unscheduled, longContent],
          meetings: [unscheduled],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chưa có lịch'), findsWidgets);
    expect(find.text('Chưa có địa điểm'), findsWidgets);
    expect(find.text('Sự kiện chưa đặt tên'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
