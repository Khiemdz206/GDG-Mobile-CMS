import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gdgocms/features/events/ui/event_detail_screen.dart';
import 'package:gdgocms/features/events/ui/event_form_screen.dart';
import 'package:gdgocms/features/events/ui/meetings_screen.dart';
import 'package:gdgocms/features/explore/ui/explore_screen.dart';
import 'package:gdgocms/features/leaderboards/ui/leaderboards_screen.dart';
import 'package:gdgocms/features/memories/ui/memory_detail_screen.dart';
import 'package:gdgocms/features/memories/ui/post_memory_screen.dart';
import 'package:gdgocms/features/settings/ui/settings_screen.dart';
import 'package:gdgocms/features/tools/ui/tools_screen.dart';
import 'package:gdgocms/features/login/ui/login_screen.dart';
import 'package:gdgocms/features/login/ui/onboarding_screen.dart';
import 'package:gdgocms/features/login/ui/register_screen.dart';
import 'package:gdgocms/features/main/ui/home/ui/home_screen.dart';
import 'package:gdgocms/features/login/ui/forgot_password_dialog.dart';

class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String events = '/events';
  static const String eventDetail = '/events/detail';
  static const String eventCreate = '/events/new';
  static const String explore = '/explore';
  static const String leaderboards = '/leaderboards';
  static const String tools = '/tools';
  static const String settings = '/settings';
  static const String memoryDetail = '/memories/detail';
  static const String postMemory = '/memories/new';
  static const String resetPassword = '/reset-password';
}

class AppRouter {
  static GoRouter createRouter({required String initialLocation}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const SignInScreen(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: AppRoutes.events,
          builder: (context, state) => const MeetingsScreen(),
        ),
        GoRoute(
          path: AppRoutes.eventDetail,
          pageBuilder: (context, state) {
            final data = resolveEventDetail(
              state.uri.queryParameters['id'],
              state.extra,
            );
            return CustomTransitionPage<void>(
              key: state.pageKey,
              opaque: false,
              barrierColor: Colors.black38,
              child: EventDetailScreen(
                key: ValueKey(data?['id']),
                data: data,
                onClose: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.events);
                  }
                },
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) =>
                      SlideTransition(
                        position:
                            Tween(
                              begin: const Offset(0, 1),
                              end: Offset.zero,
                            ).animate(
                              animation.drive(
                                CurveTween(curve: Curves.easeOutCubic),
                              ),
                            ),
                        child: child,
                      ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.eventCreate,
          builder: (context, state) => const EventFormScreen(),
        ),
        GoRoute(
          path: AppRoutes.explore,
          builder: (context, state) => const ExploreScreen(),
        ),
        GoRoute(
          path: AppRoutes.leaderboards,
          builder: (context, state) => const LeaderboardsScreen(),
        ),
        GoRoute(
          path: AppRoutes.tools,
          builder: (context, state) => const ToolsScreen(),
        ),
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: AppRoutes.memoryDetail,
          builder: (context, state) => const MemoryDetailScreen(),
        ),
        GoRoute(
          path: AppRoutes.postMemory,
          builder: (context, state) => const PostMemoryScreen(),
        ),
        GoRoute(
          path: AppRoutes.resetPassword,
          builder: (context, state) => const ResetPasswordScreen(),
        ),
      ],
    );
  }
}
