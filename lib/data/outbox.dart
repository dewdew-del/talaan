import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'local_db.dart';

enum Condition {
  ok('ok'),
  damaged('damaged'),
  missingParts('missing_parts');

  const Condition(this.db);
  final String db; // value in borrow_items.condition
}

/// What the outbox needs from the server, so tests can use a fake.
abstract class RemoteApi {
  Future<void> uploadPhoto(String path, File file);
  Future<void> upsertBorrow(Map<String, dynamic> row);
  Future<void> upsertBorrowItems(List<Map<String, dynamic>> rows);
  Future<void> updateBorrowItem(String borrowId, String equipmentId, Map<String, dynamic> changes);
}

class SupabaseRemoteApi implements RemoteApi {
  SupabaseRemoteApi(this._c);
  final SupabaseClient _c;

  @override
  Future<void> uploadPhoto(String path, File file) => _c.storage
      .from('borrow-photos')
      .upload(path, file, fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'));

  @override
  Future<void> upsertBorrow(Map<String, dynamic> row) => _c.from('borrows').upsert(row);

  // Only the key columns, so a retry never clears a return that already landed.
  @override
  Future<void> upsertBorrowItems(List<Map<String, dynamic>> rows) => _c.from('borrow_items').upsert(rows);

  @override
  Future<void> updateBorrowItem(String borrowId, String equipmentId, Map<String, dynamic> changes) =>
      _c.from('borrow_items').update(changes).eq('borrow_id', borrowId).eq('equipment_id', equipmentId);
}

String _utc(DateTime t) => t.toUtc().toIso8601String();

Future<Directory> _defaultPhotoDir() async =>
    Directory('${(await getApplicationDocumentsDirectory()).path}/outbox_photos');

/// The handover photo still waiting to upload, or null once it has gone up.
Future<File?> pendingPhoto(String borrowId) async {
  final f = File('${(await _defaultPhotoDir()).path}/$borrowId.jpg');
  return f.existsSync() ? f : null;
}

/// Saves a handover locally and queues it. The photo is copied to [photoDir]
/// (app documents by default) because the camera's temp file may be deleted
/// before the phone is back online. A borrow that already exists is left alone.
Future<void> enqueueBorrow(
  LocalDb db,
  Borrow b,
  List<String> itemIds,
  File photo, {
  Directory? photoDir,
}) async {
  final known = await (db.select(db.borrows)..where((t) => t.id.equals(b.id))).getSingleOrNull();
  if (known != null) return; // the QR was scanned twice
  final dir = photoDir ?? await _defaultPhotoDir();
  await dir.create(recursive: true);
  final kept = await photo.copy('${dir.path}/${b.id}.jpg');
  final borrow = b.copyWith(photoPath: Value('${b.id}.jpg'));
  await db.transaction(() async {
    await db.putBorrow(borrow, itemIds);
    await db
        .into(db.outbox)
        .insert(
          OutboxCompanion.insert(
            kind: 'borrow',
            borrowId: b.id,
            payload: jsonEncode({
              'borrow': {
                'id': borrow.id,
                'borrower_id': borrow.borrowerId,
                'title': borrow.title,
                'requested_at': _utc(borrow.requestedAt),
                'handed_over_at': _utc(borrow.handedOverAt),
                'handed_over_by': borrow.handedOverBy,
                'photo_path': borrow.photoPath,
                'status': 'open',
              },
              'items': itemIds,
              'photo': kept.path,
            }),
          ),
        );
  });
}

/// Marks one item returned locally and queues the change.
Future<void> enqueueReturn(
  LocalDb db,
  String borrowId,
  String equipmentId,
  Condition c,
  String? note, {
  required String by,
  DateTime? at,
}) async {
  final when = at ?? DateTime.now();
  await db.transaction(() async {
    await db.returnItem(
      borrowId: borrowId,
      equipmentId: equipmentId,
      at: when,
      by: by,
      condition: c.db,
      note: note,
    );
    await db
        .into(db.outbox)
        .insert(
          OutboxCompanion.insert(
            kind: 'return',
            borrowId: borrowId,
            payload: jsonEncode({
              'equipment_id': equipmentId,
              'changes': {'returned_at': _utc(when), 'returned_to': by, 'condition': c.db, 'note': note},
            }),
          ),
        );
  });
}

Future<bool>? _running;

/// Sends queued writes in order: photo, then borrow row, then items; returns after.
/// Stops at the first failure so nothing goes out of order; the next run retries.
/// Every write is keyed by UUID, so a retry is safe. Returns true when the outbox is empty.
Future<bool> pushOutbox(LocalDb db, RemoteApi api) =>
    _running ??= _push(db, api).whenComplete(() => _running = null);

Future<bool> _push(LocalDb db, RemoteApi api) async {
  final entries = await (db.select(db.outbox)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  for (final e in entries) {
    final p = jsonDecode(e.payload) as Map<String, dynamic>;
    try {
      if (e.kind == 'borrow') {
        final photo = File(p['photo'] as String);
        if (photo.existsSync()) await api.uploadPhoto('${e.borrowId}.jpg', photo);
        await api.upsertBorrow(p['borrow'] as Map<String, dynamic>);
        await api.upsertBorrowItems([
          for (final id in p['items'] as List) {'borrow_id': e.borrowId, 'equipment_id': id},
        ]);
        await (db.delete(db.outbox)..where((t) => t.id.equals(e.id))).go();
        if (photo.existsSync()) await photo.delete();
      } else {
        await api.updateBorrowItem(
          e.borrowId,
          p['equipment_id'] as String,
          p['changes'] as Map<String, dynamic>,
        );
        await (db.delete(db.outbox)..where((t) => t.id.equals(e.id))).go();
      }
    } catch (err) {
      // shortcut: a row the server always refuses blocks the queue; QR validation keeps
      // bad rows out. Add a "failed" state with an admin-visible error if it ever happens.
      debugPrint('Outbox push stopped at entry ${e.id}: $err');
      return false;
    }
  }
  return true;
}
