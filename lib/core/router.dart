import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../screens/add_word_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/flashcard_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/mascot_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/review_intro_screen.dart';
import '../screens/review_quiz_screen.dart';
import '../screens/shell_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/treasury_screen.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';

int _intParam(GoRouterState s, String key) => int.tryParse(s.uri.queryParameters[key] ?? '') ?? 0;

GoRouter buildRouter(AuthViewModel auth, SettingsViewModel settings) => GoRouter(
      initialLocation: '/splash',
      refreshListenable: Listenable.merge([auth, settings]),
      redirect: (context, state) {
        final loc = state.matchedLocation;
        if (loc == '/splash') return null;
        if (!settings.onboardingDone) return loc == '/onboarding' ? null : '/onboarding';
        if (!auth.loggedIn) return loc == '/login' ? null : '/login';
        if (loc == '/login' || loc == '/onboarding') return '/home';
        return null;
      },
      routes: [
        GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
        GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
        GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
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
              GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
            ]),
          ],
        ),
        GoRoute(path: '/add', builder: (c, s) => AddWordScreen(prefill: s.uri.queryParameters['word'])),
        GoRoute(path: '/mascot', builder: (c, s) => const MascotScreen()),
        GoRoute(
          path: '/explore/cards',
          builder: (c, s) => FlashcardScreen(theme: _intParam(s, 'theme'), level: _intParam(s, 'level')),
        ),
        GoRoute(path: '/review', builder: (c, s) => const ReviewIntroScreen()),
        GoRoute(path: '/review/quiz', builder: (c, s) => ReviewQuizScreen(word: s.uri.queryParameters['word'])),
      ],
    );
