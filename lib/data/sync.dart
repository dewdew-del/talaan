import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'local_db.dart';
import 'outbox.dart';
import 'sync_pull.dart';

/// Push the outbox, then pull fresh rows. Runs when the app opens, when the
/// connection comes back, and after each save (callers use [run]).
class Sync {
  Sync(this._client, this._db);

  final SupabaseClient _client;
  final LocalDb _db;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  void start() {
    run();
    _sub = Connectivity().onConnectivityChanged.listen((r) {
      if (!r.contains(ConnectivityResult.none)) run();
    });
  }

  Future<void> run() async {
    try {
      await pushOutbox(_db, SupabaseRemoteApi(_client));
      await pullAll(_client, _db); // safe even if the push stopped: pull skips queued borrows
    } catch (e) {
      debugPrint('Sync failed (offline?): $e');
    }
  }

  void dispose() => _sub?.cancel();
}

final syncProvider = Provider<Sync>((ref) {
  final s = Sync(Supabase.instance.client, ref.watch(localDbProvider))..start();
  ref.onDispose(s.dispose);
  return s;
});
