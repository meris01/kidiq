import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../features/games/game_launcher.dart';
import '../features/games/shared/session_complete_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/quests/quests_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shop/shop_screen.dart';
import '../features/splash/splash_screen.dart';
import '../models/lesson_path.dart';
import '../models/session_result.dart';
import '../services/progress_provider.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Routing: splash → onboarding (first launch) or home; bottom-nav shell
/// with Home/Quests/Shop/Profile; games and settings pushed full-screen
/// over the shell.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final hasName = ref.read(playerNameProvider) != null;
      final loc = state.matchedLocation;
      if (!hasName && loc != '/onboarding' && loc != '/splash') {
        return '/onboarding';
      }
      if (hasName && loc == '/onboarding') return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/quests',
              builder: (context, state) => const QuestsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/shop',
              builder: (context, state) => const ShopScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/game',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            GameLauncher(config: state.extra! as GameLaunchConfig),
      ),
      GoRoute(
        path: '/session-complete',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            SessionCompleteScreen(result: state.extra! as SessionResult),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});

/// Bottom-nav shell around the four tabs.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(
            i,
            initialLocation: i == shell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_rounded),
              label: 'Quests',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront_rounded),
              label: 'Shop',
            ),
            NavigationDestination(
              icon: Icon(Icons.face_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
