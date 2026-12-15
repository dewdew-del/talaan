import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin/admin_home.dart';
import 'auth/auth_repository.dart';
import 'auth/pending_screen.dart';
import 'auth/sign_in_screen.dart';
import 'borrower/borrower_home.dart';
import 'data/local_db.dart';
import 'data/sync.dart';

/// Picks the first screen from the sign-in gate.
class AppRouter extends ConsumerWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Signed out: forget that user's synced rows so the next person sees only their own.
    ref.listen(gateProvider, (prev, next) {
      if (next.value == Gate.signedOut && prev?.value != Gate.signedOut) {
        ref.read(localDbProvider).clearUserData();
      }
    });
    return ref
        .watch(gateProvider)
        .when(
          loading: () => const Scaffold(
            body: Center(
              child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
            ),
          ),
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
              Gate.borrower => const BorrowerHome(),
              Gate.admin => const AdminHome(),
            };
          },
        );
  }
}
