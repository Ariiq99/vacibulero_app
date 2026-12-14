import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'viewmodels/words_viewmodel.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => WordsViewModel()..load(),
      child: const VacibuleroApp(),
    ),
  );
}

class VacibuleroApp extends StatelessWidget {
  const VacibuleroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Vacibulero',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: appRouter,
    );
  }
}
