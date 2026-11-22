import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talaan/admin/handover_controller.dart';
import 'package:talaan/borrow/qr_payload.dart';
import 'package:talaan/data/local_db.dart';

const _ana = '22222222-2222-4222-8222-222222222222';
const _joy = '55555555-5555-4555-8555-555555555555';
const _cam = '33333333-3333-4333-8333-333333333333';
const _lens = '44444444-4444-4444-8444-444444444444';
const _req = '11111111-1111-4111-8111-111111111111';

final _made = DateTime.utc(2026, 11, 22, 8);

String _qr({List<String> items = const [_cam, _lens], String borrower = _ana}) => encodeRequest(
  BorrowRequest(id: _req, borrowerId: borrower, title: 'Intramurals Day 2', itemIds: items, createdAt: _made),
);

void main() {
  late LocalDb db;
  late Directory dir;
  late File photo;
  late DateTime now;
  late HandoverController c;

  setUp(() async {
    db = LocalDb(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('talaan_handover');
    photo = await File('${dir.path}/shot.jpg').writeAsBytes([1, 2, 3]);
    now = _made.add(const Duration(minutes: 2));
    c = HandoverController(db, now: () => now, photoDir: dir);
    await db.applyPull(
      equipment: [
        {'id': _cam, 'name': 'Canon 80D', 'status': 'available'},
        {'id': _lens, 'name': 'Canon 50mm', 'status': 'available'},
      ],
      borrows: [],
      borrowItems: [],
      profiles: [
        {'id': _ana, 'email': 'ana@bisu.edu.ph', 'role': 'borrower', 'status': 'approved'},
        {'id': _joy, 'email': 'joy@bisu.edu.ph', 'role': 'admin', 'status': 'approved'},
      ],
      outIds: [],
    );
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('an expired QR is refused and nothing is saved', () async {
    now = _made.add(qrLifetime + const Duration(seconds: 1));
    expect(await c.scan(_qr()), isA<ScanExpired>());
    expect(await db.select(db.borrows).get(), isEmpty);
    expect(await db.select(db.outbox).get(), isEmpty);
  });

  test('garbage is invalid', () async {
    expect(await c.scan('hello'), isA<ScanInvalid>());
  });

  test('a good QR comes back ok with no warnings', () async {
    final r = await c.scan(_qr()) as ScanOk;
    expect(r.request.itemIds, [_cam, _lens]);
    expect(r.warnings, isEmpty);
    expect(r.borrower.email, 'ana@bisu.edu.ph');
  });

  test('an item already out on this phone comes back as a warning', () async {
    await db.putBorrow(
      Borrow(
        id: 'old',
        borrowerId: _joy,
        title: 'Earlier',
        requestedAt: _made,
        handedOverAt: _made,
        handedOverBy: _joy,
        status: 'open',
      ),
      [_lens],
    );
    final r = await c.scan(_qr()) as ScanOk;
    expect(r.warnings, {_lens});
  });

  test('items or a borrower this phone does not know are refused', () async {
    expect(await c.scan(_qr(items: [_cam, '66666666-6666-4666-8666-666666666666'])), isA<ScanInvalid>());
    expect(await c.scan(_qr(borrower: '77777777-7777-4777-8777-777777777777')), isA<ScanInvalid>());
  });

  test('save writes the handover time, the admin and status open', () async {
    final r = await c.scan(_qr()) as ScanOk;
    now = now.add(const Duration(minutes: 1));
    await c.save(r.request, photo, _joy);
    final b = await db.select(db.borrows).getSingle();
    expect(b.handedOverAt.toUtc(), now);
    expect(b.handedOverBy, _joy);
    expect(b.status, 'open');
    expect(b.requestedAt.toUtc(), _made);
    expect(await db.select(db.outbox).get(), hasLength(1));
  });

  test('the same QR scanned again after saving is refused as already saved', () async {
    final r = await c.scan(_qr()) as ScanOk;
    await c.save(r.request, photo, _joy);
    final again = await c.scan(_qr());
    expect(again, isA<ScanInvalid>());
    expect((again as ScanInvalid).reason, contains('already'));
    await c.save(r.request, photo, _joy);
    expect(await db.select(db.borrows).get(), hasLength(1));
  });
}
