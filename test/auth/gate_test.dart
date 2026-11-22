import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:talaan/auth/auth_repository.dart';

Session _session(String email) => Session(
      accessToken: 'token',
      tokenType: 'bearer',
      user: User(
        id: 'u1',
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: '2026-11-22T00:00:00Z',
        email: email,
      ),
    );

Profile _profile({String role = 'borrower', String status = 'approved'}) =>
    Profile(id: 'u1', email: 'a@bisu.edu.ph', role: role, status: status);

void main() {
  test('no session is signed out', () {
    expect(gateFor(null, null), Gate.signedOut);
  });

  test('a non-BISU email is the wrong domain', () {
    expect(gateFor(_session('a@gmail.com'), _profile()), Gate.wrongDomain);
  });

  test('a pending profile waits for approval', () {
    expect(gateFor(_session('a@bisu.edu.ph'), _profile(status: 'pending')), Gate.pending);
  });

  test('no profile yet counts as pending', () {
    expect(gateFor(_session('a@bisu.edu.ph'), null), Gate.pending);
  });

  test('an approved admin is admin', () {
    expect(gateFor(_session('A@BISU.EDU.PH'), _profile(role: 'admin')), Gate.admin);
  });

  test('an approved borrower is borrower', () {
    expect(gateFor(_session('a@bisu.edu.ph'), _profile()), Gate.borrower);
  });

  test('a deactivated admin is deactivated', () {
    expect(gateFor(_session('a@bisu.edu.ph'), _profile(role: 'admin', status: 'deactivated')),
        Gate.deactivated);
  });
}
