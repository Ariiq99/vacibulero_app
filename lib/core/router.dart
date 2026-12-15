import 'package:go_router/go_router.dart';

import '../screens/add_word_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/flashcard_screen.dart';
import '../screens/home_screen.dart';
import '../screens/placeholder_screen.dart';
import '../screens/review_intro_screen.dart';
import '../screens/review_quiz_screen.dart';
import '../screens/shell_screen.dart';
import '../screens/treasury_screen.dart';

int _intParam(GoRouterState s, String key) => int.tryParse(s.uri.queryParameters[key] ?? '') ?? 0;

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
          GoRoute(path: '/explore', builder: (c, s) => const ExploreScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/profile',
            builder: (c, s) => const PlaceholderScreen(title: 'Profile', note: 'Coming in a later sprint'),
          ),
        ]),
      ],
    ),
    GoRoute(path: '/add', builder: (c, s) => AddWordScreen(prefill: s.uri.queryParameters['word'])),
    GoRoute(
      path: '/explore/cards',
      builder: (c, s) => FlashcardScreen(theme: _intParam(s, 'theme'), level: _intParam(s, 'level')),
    ),
    GoRoute(path: '/review', builder: (c, s) => const ReviewIntroScreen()),
    GoRoute(path: '/review/quiz', builder: (c, s) => ReviewQuizScreen(word: s.uri.queryParameters['word'])),
  ],
);
