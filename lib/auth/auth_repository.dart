import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Web OAuth client ID (public, not a secret). Google signs the ID token for it,
/// and Supabase checks the token against the same ID.
const googleWebClientId = '5639497006-3mndnmq18hugh2mtto1iq5aco8krkiae.apps.googleusercontent.com';
const bisuDomain = 'bisu.edu.ph';

enum Gate { signedOut, wrongDomain, pending, borrower, admin, deactivated }

class Profile {
  const Profile({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
    this.fullName,
    this.avatarPath,
  });

  final String id;
  final String email;
  final String? fullName;
  final String? avatarPath;
  final String role; // borrower | admin
  final String status; // pending | approved | deactivated

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
    id: j['id'] as String,
    email: j['email'] as String,
    fullName: j['full_name'] as String?,
    avatarPath: j['avatar_path'] as String?,
    role: j['role'] as String,
    status: j['status'] as String,
  );
}

/// Which part of the app this person may see.
Gate gateFor(Session? s, Profile? p) {
  if (s == null) return Gate.signedOut;
  if (!(s.user.email ?? '').toLowerCase().endsWith('@$bisuDomain')) return Gate.wrongDomain;
  if (p == null || p.status == 'pending') return Gate.pending;
  if (p.status == 'deactivated') return Gate.deactivated;
  return p.role == 'admin' ? Gate.admin : Gate.borrower;
}

/// Re-checks the gate on every auth event, always from the *current* session.
/// onAuthStateChange replays every past event to a new listener (it is a ReplaySubject),
/// so an old signedOut must not flash the sign-in screen or clear the profile.
Stream<Gate> gateStream(
  Stream<Object?> events,
  Session? Function() currentSession,
  Future<Profile?> Function(Session?) loadProfile,
) => events.asyncMap((_) async {
  final s = currentSession();
  return gateFor(s, await loadProfile(s));
});

/// Thrown when the server refuses the account (the BISU-only trigger).
class WrongDomain implements Exception {}

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;
  static const _profileKey = 'profile';

  /// The profile behind the latest gate. Set before the gate turns borrower/admin.
  Profile? profile;

  Stream<Gate> watchGate() => gateStream(
    _client.auth.onAuthStateChange,
    () => _client.auth.currentSession,
    (s) async => profile = await _loadProfile(s),
  );

  /// Fetches the profile online and caches it, so the app still opens offline.
  Future<Profile?> _loadProfile(Session? s) async {
    final prefs = await SharedPreferences.getInstance();
    if (s == null) {
      await prefs.remove(_profileKey);
      return null;
    }
    try {
      final row = await _client.from('profiles').select().eq('id', s.user.id).maybeSingle();
      if (row == null) return null;
      await prefs.setString(_profileKey, jsonEncode(row));
      return Profile.fromJson(row);
    } catch (_) {
      // Offline (or the server hiccuped): fall back to the last profile we saw.
      final cached = prefs.getString(_profileKey);
      if (cached == null) return null;
      final p = Profile.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      return p.id == s.user.id ? p : null;
    }
  }

  /// Returns false if the person closed the Google picker.
  Future<bool> signIn() async {
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) throw const AuthException('Google gave no ID token');
    try {
      await _client.auth.signInWithIdToken(provider: OAuthProvider.google, idToken: idToken);
    } on AuthException catch (e) {
      // The BISU-only trigger aborts the user insert; GoTrue reports it as a database error.
      if (e.message.toLowerCase().contains('database error')) {
        await GoogleSignIn.instance.signOut();
        throw WrongDomain();
      }
      rethrow;
    }
    return true;
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _client.auth.signOut();
  }
}

final authRepositoryProvider = Provider((ref) => AuthRepository(Supabase.instance.client));

/// Invalidate this to re-check the profile (e.g. "Check again" on the pending screen).
final gateProvider = StreamProvider<Gate>((ref) => ref.watch(authRepositoryProvider).watchGate());
