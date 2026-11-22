import 'package:supabase_flutter/supabase_flutter.dart';

import 'local_db.dart';

/// Pulls everything this user's role may read (RLS decides) into the phone.
// shortcut: full pull every time; fine for ~20 items and a few thousand borrows, switch to
// an updated_at delta if pulls get slow.
Future<void> pullAll(SupabaseClient c, LocalDb db) async {
  final results = await Future.wait([
    _all(c, 'equipment'),
    _all(c, 'borrows'),
    _all(c, 'borrow_items'),
    _all(c, 'profiles'),
  ]);
  final outIds = (await c.rpc('out_equipment_ids') as List).map((e) => e.toString()).toList();
  await db.applyPull(
    equipment: results[0],
    borrows: results[1],
    borrowItems: results[2],
    profiles: results[3],
    outIds: outIds,
  );
}

/// Supabase returns at most 1000 rows per request, so page through.
Future<List<Map<String, dynamic>>> _all(SupabaseClient c, String table) async {
  const page = 1000;
  final rows = <Map<String, dynamic>>[];
  while (true) {
    final batch = await c.from(table).select().range(rows.length, rows.length + page - 1);
    rows.addAll(batch);
    if (batch.length < page) return rows;
  }
}
