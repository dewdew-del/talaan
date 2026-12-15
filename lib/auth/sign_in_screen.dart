import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logo.dart';
import '../theme.dart';
import 'auth_repository.dart';

/// Mockup 1. [error] is shown under the button (e.g. "Use your BISU account").
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.error});

  final String? error;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).signIn();
    } on WrongDomain {
      _error = 'Use your BISU account';
    } catch (_) {
      _error = 'Sign-in failed. Check your connection and try again.';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final error = _error ?? widget.error;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: TalaanColors.card,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TalaanLogo(),
                    const SizedBox(height: 24),
                    Text(
                      'Welcome to Talaan',
                      style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.8),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Borrow and track the publication's equipment.",
                      style: text.bodyLarge?.copyWith(color: TalaanColors.muted, height: 1.5),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: _busy ? null : _signIn,
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                child: _busy
                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // shortcut: a blue "G" letter, not Google's 4-color logo; swap in the official SVG asset if branding matters.
                          Text(
                            'G',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF4285F4),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Continue with Google',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
              Text(
                error ?? 'BISU accounts only',
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(
                  fontSize: 13,
                  color: error == null ? TalaanColors.muted : TalaanColors.late,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
