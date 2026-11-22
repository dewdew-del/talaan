import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme.dart';
import 'auth_repository.dart';

/// Shown to pending accounts (and, with other text, to deactivated ones).
class PendingScreen extends ConsumerWidget {
  const PendingScreen({
    super.key,
    this.title = 'Waiting for admin approval',
    this.message = 'An admin needs to approve your account before you can borrow.',
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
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
                    Text(title, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(message, style: text.bodyLarge?.copyWith(color: TalaanColors.muted)),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () => ref.invalidate(gateProvider),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: const Text('Check again'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
                child: const Text('Sign out', style: TextStyle(color: TalaanColors.muted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
