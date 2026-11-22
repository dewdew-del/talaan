import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth/auth_repository.dart';
import 'auth/pending_screen.dart';
import 'auth/sign_in_screen.dart';
import 'data/sync.dart';

/// Picks the first screen from the sign-in gate.
class AppRouter extends ConsumerWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(gateProvider)
        .when(
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => const SignInScreen(error: 'Something went wrong. Try again.'),
          data: (gate) {
            // Approved users keep a local copy in sync.
            if (gate == Gate.borrower || gate == Gate.admin) ref.watch(syncProvider);
            return switch (gate) {
              Gate.signedOut => const SignInScreen(),
              Gate.wrongDomain => const SignInScreen(error: 'Use your BISU account'),
              Gate.pending => const PendingScreen(),
              Gate.deactivated => const PendingScreen(
                title: 'Account deactivated',
                message: 'Ask an admin if you think this is a mistake.',
              ),
              Gate.borrower => const _Home(label: 'Borrower'),
              Gate.admin => const _Home(label: 'Admin'),
            };
          },
        );
  }
}

// shortcut: placeholder homes until the borrower (Task 7) and admin (Tasks 8-10) screens exist.
class _Home extends ConsumerWidget {
  const _Home({required this.label});

  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Signed in as $label'),
          TextButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: const Text('Sign out'),
          ),
        ],
      ),
    ),
  );
}
