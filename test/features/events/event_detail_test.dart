import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/features/events/data/fake_events.dart';
import 'package:gdgocms/features/events/ui/event_detail_screen.dart';

void main() {
  test('Nhận cả dữ liệu danh sách và id, ưu tiên id trên URL', () {
    final map = fakeEvents.last.toViewData();
    expect(resolveEventDetail(null, map), map);
    expect(
      resolveEventDetail(null, fakeEvents.first),
      fakeEvents.first.toViewData(),
    );
    expect(resolveEventDetail('fake-1', map), fakeEvents.first.toViewData());
    expect(resolveEventDetail(null, null), isNull);
    expect(resolveEventDetail('invalid', map), isNull);
    expect(resolveEventDetail(null, {}), isNull);
  });

  testWidgets('Mở trực tiếp bằng id, tham gia và huỷ trên màn nhỏ', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 540));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = AppRouter.createRouter(
      initialLocation: '/events/detail?id=fake-1',
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Flutter Workshop'), findsOneWidget);
    expect(find.text('18 người tham gia'), findsOneWidget);
    await tester.tap(find.byTooltip('Tham gia'));
    await tester.pumpAndSettle();
    expect(find.text('19 người tham gia'), findsOneWidget);
    await tester.tap(find.byTooltip('Huỷ tham gia'));
    await tester.pumpAndSettle();
    expect(find.text('18 người tham gia'), findsOneWidget);
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Ghi chú');
    expect(find.text('Ghi chú'), findsOneWidget);
  });

  testWidgets('Thiếu id hiển thị thông báo', (tester) async {
    final router = AppRouter.createRouter(initialLocation: '/events/detail');
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy sự kiện'), findsOneWidget);
  });

  testWidgets('Mở từ danh sách bằng extra và đóng về màn trước', (
    tester,
  ) async {
    final router = AppRouter.createRouter(
      initialLocation: AppRoutes.leaderboards,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.push<void>(
      AppRoutes.eventDetail,
      extra: fakeEvents.last.toViewData(),
    );
    await tester.pumpAndSettle();
    expect(find.text(fakeEvents.last.title), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailScreen), findsNothing);
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.leaderboards,
    );
  });

  testWidgets('Kéo tay nắm để đóng sheet', (tester) async {
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: EventDetailScreen(data: null, onClose: () => closed = true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.dragFrom(
      tester.getCenter(find.bySemanticsLabel("Đóng")),
      const Offset(0, 250),
    );
    await tester.pumpAndSettle();
    expect(closed, isTrue);
  });
}
