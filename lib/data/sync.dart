import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'local_db.dart';
import 'outbox.dart';
import 'sync_pull.dart';

/// Wraps [f] so calls run one after another. A call made while one is running gets its
/// own full run afterwards, so a write queued mid-upload is still sent.
Future<void> Function() serial(Future<void> Function() f) {
  Future<void> last = Future.value();
  return () => last = last.catchError((_) {}).then((_) => f());
}

/// Push the outbox, then pull fresh rows. Runs when the app opens, when the
/// connection comes back, and after each save (callers use [run]).
class Sync {
  Sync(this._client, this._db);

  final SupabaseClient _client;
  final LocalDb _db;
  StreamSubscription<List<ConnectivityResult>>? _sub;
  late final Future<void> Function() run = serial(_once);

  /// Completes after the first push+pull (even if it failed offline), so screens can
  /// show skeletons instead of an empty list while a new phone downloads its data.
  late final Future<void> firstRun;

  void start() {
    firstRun = run();
    _sub = Connectivity().onConnectivityChanged.listen((r) {
      if (!r.contains(ConnectivityResult.none)) run();
    });
  }

  Future<void> _once() async {
    try {
      await pushOutbox(_db, SupabaseRemoteApi(_client));
      await pullAll(_client, _db); // safe even if the push stopped: pull skips queued borrows
    } catch (e) {
      debugPrint('Sync failed (offline?): $e');
    }
  }

  void dispose() => _sub?.cancel();
}

/// autoDispose: stops when nobody is signed in, and starts (with a first sync) on the
/// next sign-in, so a second person on the same phone gets their own data at once.
final syncProvider = Provider.autoDispose<Sync>((ref) {
  final s = Sync(Supabase.instance.client, ref.watch(localDbProvider))..start();
  ref.onDispose(s.dispose);
  return s;
});

/// Loading while the first sync after sign-in is still running.
final firstSyncProvider = FutureProvider.autoDispose<void>((ref) => ref.watch(syncProvider).firstRun);
