import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';
import 'package:gdgocms/features/explore/ui/explore_screen.dart';
import 'package:gdgocms/features/memories/ui/post_memory_screen.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  test('mở app ở đúng route được truyền vào', () {
    final router = AppRouter.createRouter(initialLocation: AppRoutes.login);
    addTearDown(router.dispose);

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
  });

  test('mỗi route có đường dẫn riêng', () {
    const paths = [
      AppRoutes.onboarding,
      AppRoutes.login,
      AppRoutes.register,
      AppRoutes.home,
      AppRoutes.events,
      AppRoutes.eventDetail,
      AppRoutes.eventCreate,
      AppRoutes.explore,
      AppRoutes.leaderboards,
      AppRoutes.tools,
      AppRoutes.settings,
      AppRoutes.memoryDetail,
      AppRoutes.postMemory,
      AppRoutes.resetPassword,
    ];
    expect(paths.toSet(), hasLength(paths.length));
  });

  const newScreens = [
    AppRoutes.eventCreate,
    AppRoutes.leaderboards,
    AppRoutes.tools,
    AppRoutes.settings,
    AppRoutes.memoryDetail,
  ];
  for (final path in newScreens) {
    testWidgets('route $path mở được màn của nó', (tester) async {
      final router = AppRouter.createRouter(initialLocation: path);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      expect(find.byType(ComingSoon), findsOneWidget);
    });
  }

  testWidgets('route ${AppRoutes.postMemory} mở được màn đăng ảnh Memories', (
    tester,
  ) async {
    final router = AppRouter.createRouter(
      initialLocation: AppRoutes.postMemory,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    expect(find.byType(PostMemoryScreen), findsOneWidget);
  });

  testWidgets('route /explore mở được ExploreScreen', (tester) async {
    final router = AppRouter.createRouter(initialLocation: AppRoutes.explore);
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    expect(find.byType(ExploreScreen), findsOneWidget);
  });
}
