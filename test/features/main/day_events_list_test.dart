import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/features/events/data/event.dart';
import 'package:gdgocms/features/main/ui/home/ui/homepage.dart';
import 'package:gdgocms/features/main/ui/home/ui/widgets/day_events_list.dart';

Event _makeEvent({
  required String id,
  required String title,
  DateTime? startAt,
  String authorName = 'Team Mobile',
  String location = 'D3-301',
}) {
  return Event(
    id: id,
    title: title,
    description: 'Mô tả sự kiện',
    location: location,
    startAt: startAt,
    authorName: authorName,
    participantCount: 10,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('eventsForDay', () {
    test('lọc đúng sự kiện trong ngày và sắp theo giờ tăng dần', () {
      final List<Event> sample = <Event>[
        _makeEvent(
          id: 'late',
          title: 'Họp tối',
          startAt: DateTime(2026, 12, 22, 20, 0),
        ),
        _makeEvent(
          id: 'other-day',
          title: 'Ngày khác',
          startAt: DateTime(2026, 12, 24, 14, 0),
        ),
        _makeEvent(
          id: 'morning',
          title: 'Workshop sáng',
          startAt: DateTime(2026, 12, 22, 9, 30),
        ),
        _makeEvent(id: 'no-date', title: 'Chưa có lịch', startAt: null),
      ];

      // TableCalendar truyền ngày dạng UTC midnight.
      final List<Event> result = eventsForDay(
        sample,
        DateTime.utc(2026, 12, 22),
      );

      expect(result.map((Event e) => e.id).toList(), <String>[
        'morning',
        'late',
      ]);
    });

    test('ngày không có sự kiện trả về danh sách rỗng', () {
      final List<Event> sample = <Event>[
        _makeEvent(
          id: 'e1',
          title: 'Workshop',
          startAt: DateTime(2026, 12, 22, 9, 0),
        ),
      ];

      expect(eventsForDay(sample, DateTime.utc(2026, 12, 23)), isEmpty);
    });
  });

  group('formatEventTime & eventDotColor', () {
    test('định dạng giờ dạng HHhmm và xử lý khi thiếu giờ', () {
      expect(formatEventTime(DateTime(2026, 12, 22, 9, 5)), '09h05');
      expect(formatEventTime(DateTime(2026, 12, 22, 21, 0)), '21h00');
      expect(formatEventTime(null), '--h--');
    });

    test('màu chấm xoay vòng theo bảng màu AppColors', () {
      expect(eventDotColor(0), AppColors.red);
      expect(eventDotColor(1), AppColors.yellow);
      expect(eventDotColor(2), AppColors.primary);
      expect(eventDotColor(3), AppColors.blue);
      expect(eventDotColor(4), AppColors.grey);
      expect(eventDotColor(5), AppColors.red);
    });
  });

  group('DayEventsList widget', () {
    testWidgets('hiện trạng thái trống khi ngày chưa có sự kiện', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DayEventsList(
              selectedDay: DateTime(2026, 12, 23),
              events: const <Event>[],
            ),
          ),
        ),
      );

      expect(find.text('Không có sự kiện ngày 23/12'), findsOneWidget);
    });

    testWidgets('hiển thị danh sách sự kiện và gọi callback khi bấm vào', (
      WidgetTester tester,
    ) async {
      Event? tapped;
      final Event workshop = _makeEvent(
        id: 'w1',
        title: 'Flutter Workshop',
        startAt: DateTime(2026, 12, 22, 9, 0),
        authorName: 'Team Mobile',
        location: 'D3-301',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DayEventsList(
              selectedDay: DateTime(2026, 12, 22),
              events: <Event>[workshop],
              onEventTap: (Event event) => tapped = event,
            ),
          ),
        ),
      );

      expect(find.text('09h00'), findsOneWidget);
      expect(find.text('Flutter Workshop'), findsOneWidget);
      expect(find.text('Presenter: Team Mobile'), findsOneWidget);
      expect(find.text('D3-301'), findsOneWidget);

      await tester.tap(find.text('Flutter Workshop'));
      expect(tapped?.id, 'w1');
    });

    testWidgets('có hơn 3 sự kiện thì giới hạn chiều cao và cuộn được', (
      WidgetTester tester,
    ) async {
      final List<Event> manyEvents = List<Event>.generate(
        5,
        (int i) => _makeEvent(
          id: 'e-$i',
          title: 'Buổi họp số ${i + 1}',
          startAt: DateTime(2026, 12, 22, 9 + i, 0),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DayEventsList(
              selectedDay: DateTime(2026, 12, 22),
              events: manyEvents,
            ),
          ),
        ),
      );

      final Size listSize = tester.getSize(find.byType(DayEventsList));
      expect(listSize.height, lessThanOrEqualTo(DayEventsList.maxListHeight));
      expect(find.text('Buổi họp số 1'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Buổi họp số 5'),
        100,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text('Buổi họp số 5'), findsOneWidget);
    });
  });

  group('HomePage calendar interaction', () {
    testWidgets(
      'chọn ngày khác trên lịch cập nhật danh sách sự kiện bên dưới',
      (WidgetTester tester) async {
        final List<Event> sample = <Event>[
          _makeEvent(
            id: 'e-15',
            title: 'Workshop ngày 15',
            startAt: DateTime(2026, 12, 15, 9, 0),
          ),
          _makeEvent(
            id: 'e-17',
            title: 'Tech Talk ngày 17',
            startAt: DateTime(2026, 12, 17, 14, 0),
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: HomePage(
              events: sample,
              initialFocusDay: DateTime(2026, 12, 15),
            ),
          ),
        );

        expect(find.text('December'), findsOneWidget);
        expect(find.text('Workshop ngày 15'), findsOneWidget);
        expect(find.text('Tech Talk ngày 17'), findsNothing);
        expect(find.text('Settings'), findsOneWidget);

        // Chạm vào ngày 17 trên lịch.
        await tester.tap(find.text('17'));
        await tester.pump();

        expect(find.text('Tech Talk ngày 17'), findsOneWidget);
        expect(find.text('Workshop ngày 15'), findsNothing);

        // Chạm vào ngày 16 (không có sự kiện).
        await tester.tap(find.text('16'));
        await tester.pump();

        expect(find.text('Không có sự kiện ngày 16/12'), findsOneWidget);

        // Chuyển sang tháng trước bằng nút mũi tên.
        await tester.tap(find.byTooltip('Tháng trước'));
        await tester.pumpAndSettle();

        expect(find.text('November'), findsOneWidget);
      },
    );
  });
}
