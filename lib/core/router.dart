import 'package:go_router/go_router.dart';

import '../screens/add_word_screen.dart';
import '../screens/home_screen.dart';
import '../screens/placeholder_screen.dart';
import '../screens/shell_screen.dart';
import '../screens/treasury_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ShellScreen(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/treasury',
            builder: (c, s) => TreasuryScreen(initialQuery: s.uri.queryParameters['q']),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/explore',
            builder: (c, s) => const PlaceholderScreen(title: 'Explore', note: 'Coming in Sprint 2'),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/profile',
            builder: (c, s) => const PlaceholderScreen(title: 'Profile', note: 'Coming in a later sprint'),
          ),
        ]),
      ],
    ),
    GoRoute(
      path: '/add',
      builder: (c, s) => AddWordScreen(prefill: s.uri.queryParameters['word']),
    ),
  ],
);
