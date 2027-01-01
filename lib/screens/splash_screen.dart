import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../widgets/elephant.dart';

/// Opening screen. The router decides where to go next
/// (onboarding, login or home).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2800), _go);
  }

  void _go() {
    if (mounted) context.go('/home');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _go,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _ctrl,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, -10 * Curves.easeInOut.transform(_ctrl.value)),
                  child: child,
                ),
                child: const Elephant(size: 190),
              ),
              Text('Vacibulero', style: quoteStyle(context).copyWith(fontSize: 60)),
              Text('A word found. A word remembered.',
                  style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w700)),
              const SizedBox(height: 28),
              Text('Tap to start', style: TextStyle(color: context.c.mute, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
