import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_router.dart';
import 'auth/auth_repository.dart';
import 'theme.dart';

// Passed at build time: flutter run --dart-define-from-file=env.json (env.json is git-ignored).
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_supabaseUrl.isEmpty || _supabaseKey.isEmpty) {
    throw StateError(
      'Missing SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY. Run with --dart-define-from-file=env.json',
    );
  }
  // Supabase keeps the session on the phone, so the app opens offline after the first sign-in.
  await Supabase.initialize(url: _supabaseUrl, publishableKey: _supabaseKey);
  await GoogleSignIn.instance.initialize(serverClientId: googleWebClientId, hostedDomain: bisuDomain);
  runApp(const ProviderScope(child: TalaanApp()));
}

class TalaanApp extends StatelessWidget {
  const TalaanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Talaan',
      theme: talaanTheme(),
      debugShowCheckedModeBanner: false,
      home: const AppRouter(),
    );
  }
}
