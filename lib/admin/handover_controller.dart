import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../borrow/availability.dart';
import '../borrow/qr_payload.dart';
import '../data/local_db.dart';
import '../data/outbox.dart';
import '../data/sync.dart';

sealed class ScanResult {}

class ScanOk extends ScanResult {
  ScanOk(this.request, this.warnings, this.borrower, this.items);
  final BorrowRequest request;
  final Set<String> warnings; // item IDs this phone already shows as out
  final ProfileRow borrower;
  final List<EquipmentRow> items; // in request order
}

class ScanExpired extends ScanResult {}

class ScanInvalid extends ScanResult {
  ScanInvalid(this.reason);
  final String reason;
}

/// Scan → confirm → save, all against the admin's local copy, so it works offline.
class HandoverController {
  HandoverController(this._db, {DateTime Function()? now, this.photoDir, this.afterSave})
    : _now = now ?? DateTime.now;

  final LocalDb _db;
  final DateTime Function() _now;
  final Directory? photoDir; // tests only; null = app documents
  final void Function()? afterSave;

  Future<ScanResult> scan(String raw) async {
    final BorrowRequest r;
    try {
      r = decodeRequest(raw, now: _now().toUtc());
    } on QrExpired {
      return ScanExpired();
    } on QrInvalid {
      return ScanInvalid('Not a Talaan QR');
    }
    if (await (_db.select(_db.borrows)..where((t) => t.id.equals(r.id))).getSingleOrNull() != null) {
      return ScanInvalid('This borrow is already saved');
    }
    // A borrower or item the server doesn't know would be refused on upload and jam the outbox.
    final borrower = await (_db.select(
      _db.profiles,
    )..where((t) => t.id.equals(r.borrowerId))).getSingleOrNull();
    final rows = await (_db.select(_db.equipment)..where((t) => t.id.isIn(r.itemIds))).get();
    if (borrower == null || rows.length != r.itemIds.length) {
      return ScanInvalid(
        "This phone doesn't know this borrower or item yet. Go back, pull down to sync, then scan again.",
      );
    }
    if (borrower.status != 'approved') return ScanInvalid('This account is not approved');
    final byId = {for (final e in rows) e.id: e};
    final out = await _db.watchOutItemIds().first;
    return ScanOk(r, itemsAlreadyOut(r.itemIds, out), borrower, [for (final id in r.itemIds) byId[id]!]);
  }

  /// Saves the handover locally and queues it (photo first). A repeat is a no-op.
  Future<void> save(BorrowRequest r, File photo, String adminId) async {
    await enqueueBorrow(
      _db,
      Borrow(
        id: r.id,
        borrowerId: r.borrowerId,
        title: r.title,
        requestedAt: r.createdAt,
        handedOverAt: _now(),
        handedOverBy: adminId,
        status: 'open',
      ),
      r.itemIds,
      photo,
      photoDir: photoDir,
    );
    afterSave?.call();
  }
}

final handoverControllerProvider = Provider(
  (ref) => HandoverController(ref.watch(localDbProvider), afterSave: () => ref.read(syncProvider).run()),
);
