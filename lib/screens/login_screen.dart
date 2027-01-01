import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;

  Future<void> _google() async {
    final auth = context.read<AuthViewModel>();
    setState(() => _loading = true);
    final error = await auth.signInWithGoogle();
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
    // On success the browser opens; when the user returns, the router
    // redirects to /home automatically.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const Elephant(size: 140),
                Text('Vacibulero', style: quoteStyle(context).copyWith(fontSize: 48)),
                Text('A word found. A word remembered.', style: TextStyle(color: context.c.mute)),
                const SizedBox(height: 28),
                const Text('Welcome!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  'Masuk dengan akun Google untuk menyimpan\nkata-katamu dan melanjutkan belajar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.c.mute),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: _loading ? 'Opening Google…' : 'Continue with Google',
                  onPressed: _loading ? null : _google,
                ),
                const SizedBox(height: 12),
                Text(
                  'We only use your name and email to save your words.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.c.mute, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
