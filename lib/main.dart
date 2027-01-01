import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/router.dart';
import 'core/supabase_config.dart';
import 'core/theme.dart';
import 'services/cloud_store.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/progress_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'viewmodels/words_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
  final auth = AuthViewModel();
  final settings = SettingsViewModel();
  await settings.load();
  final router = buildRouter(auth, settings);
  final cloud = CloudStore();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>.value(value: auth),
        ChangeNotifierProvider<SettingsViewModel>.value(value: settings),
        ChangeNotifierProvider<ThemeViewModel>(
          create: (_) => ThemeViewModel()..load(),
        ),
        ChangeNotifierProxyProvider<AuthViewModel, WordsViewModel>(
          create: (_) => WordsViewModel(cloud: cloud),
          update: (_, authVm, words) => words!..bindUser(authVm.userId),
        ),
        ChangeNotifierProxyProvider<AuthViewModel, ProgressViewModel>(
          create: (_) => ProgressViewModel(cloud: cloud),
          update: (_, authVm, progress) => progress!..bindUser(authVm.userId),
        ),
      ],
      child: VacibuleroApp(router: router),
    ),
  );
}

class VacibuleroApp extends StatelessWidget {
  final GoRouter router;
  const VacibuleroApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeViewModel>().mode;
    return MaterialApp.router(
      title: 'Vacibulero',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
      routerConfig: router,
    );
  }
}
