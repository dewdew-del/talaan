import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talaan/data/local_db.dart';
import 'package:talaan/data/outbox.dart';

class FakeRemote implements RemoteApi {
  final calls = <String>[];
  Object? failOn; // name of the call that throws
  final uploads = <String>[];
  Map<String, dynamic>? lastBorrow;
  Map<String, dynamic>? lastItemChange;

  void _maybeFail(String name) {
    calls.add(name);
    if (failOn == name) throw const SocketException('offline');
  }

  @override
  Future<void> uploadPhoto(String path, File file) async {
    _maybeFail('upload');
    uploads.add(path);
  }

  @override
  Future<void> upsertBorrow(Map<String, dynamic> row) async {
    _maybeFail('borrow');
    lastBorrow = row;
  }

  @override
  Future<void> upsertBorrowItems(List<Map<String, dynamic>> rows) async => _maybeFail('items');

  @override
  Future<void> updateBorrowItem(String borrowId, String equipmentId, Map<String, dynamic> changes) async {
    _maybeFail('return');
    lastItemChange = changes;
  }
}

final _t = DateTime.utc(2026, 11, 22, 8);

Borrow _borrow(String id) => Borrow(
      id: id,
      borrowerId: 'ana',
      title: 'Intramurals Day 2',
      requestedAt: _t,
      handedOverAt: _t,
      handedOverBy: 'joy',
      status: 'open',
    );

void main() {
  late LocalDb db;
  late FakeRemote remote;
  late Directory dir;
  late File photo;

  setUp(() async {
    db = LocalDb(NativeDatabase.memory());
    remote = FakeRemote();
    dir = await Directory.systemTemp.createTemp('talaan_outbox');
    photo = await File('${dir.path}/camera.jpg').writeAsBytes([1, 2, 3]);
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<void> enqueue(String id) => enqueueBorrow(db, _borrow(id), ['cam', 'lens'], photo, photoDir: dir);

  test('the photo is uploaded before the borrow row', () async {
    await enqueue('b1');
    expect(await pushOutbox(db, remote), isTrue);
    expect(remote.calls, ['upload', 'borrow', 'items']);
    expect(remote.uploads, ['b1.jpg']);
    expect(remote.lastBorrow!['photo_path'], 'b1.jpg');
    expect(remote.lastBorrow!['handed_over_at'], '2026-11-22T08:00:00.000Z', reason: 'UTC ISO for Postgres');
  });

  test('a failed upload keeps the entry, and the borrow still shows locally', () async {
    await enqueue('b1');
    remote.failOn = 'upload';
    expect(await pushOutbox(db, remote), isFalse);
    expect(remote.calls, ['upload'], reason: 'no borrow row without its photo');
    expect(await db.select(db.outbox).get(), hasLength(1));
    expect((await db.watchOpenBorrows().first).single.borrow.id, 'b1');
    expect(await db.watchOutItemIds().first, {'cam', 'lens'});
  });

  test('the same borrow enqueued twice is one borrow and one entry', () async {
    await enqueue('b1');
    await enqueue('b1');
    expect(await db.select(db.borrows).get(), hasLength(1));
    expect(await db.select(db.outbox).get(), hasLength(1));
  });

  test('scanning again after the push is still a no-op', () async {
    await enqueue('b1');
    await pushOutbox(db, remote);
    await enqueue('b1');
    expect(await db.select(db.outbox).get(), isEmpty);
  });

  test('a successful push empties the outbox and drops the kept photo', () async {
    await enqueue('b1');
    expect(File('${dir.path}/b1.jpg').existsSync(), isTrue, reason: 'photo copied somewhere durable');
    await pushOutbox(db, remote);
    expect(await db.select(db.outbox).get(), isEmpty);
    expect(File('${dir.path}/b1.jpg').existsSync(), isFalse);
  });

  test('a retry after a failure pushes everything once it works', () async {
    await enqueue('b1');
    remote.failOn = 'borrow';
    expect(await pushOutbox(db, remote), isFalse);
    remote.failOn = null;
    expect(await pushOutbox(db, remote), isTrue);
    expect(await db.select(db.outbox).get(), isEmpty);
  });

  test('a return is saved locally, then pushed after its borrow', () async {
    await enqueue('b1');
    await enqueueReturn(db, 'b1', 'cam', Condition.missingParts, 'no cap', by: 'joy', at: _t);
    expect(await db.watchOutItemIds().first, {'lens'});
    expect(await pushOutbox(db, remote), isTrue);
    expect(remote.calls, ['upload', 'borrow', 'items', 'return']);
    expect(remote.lastItemChange, {
      'returned_at': '2026-11-22T08:00:00.000Z',
      'returned_to': 'joy',
      'condition': 'missing_parts',
      'note': 'no cap',
    });
  });

  test('when the borrow fails to push, its return waits too', () async {
    await enqueue('b1');
    await enqueueReturn(db, 'b1', 'cam', Condition.ok, null, by: 'joy', at: _t);
    remote.failOn = 'borrow';
    await pushOutbox(db, remote);
    expect(remote.calls, isNot(contains('return')));
    expect(await db.select(db.outbox).get(), hasLength(2));
  });
}
