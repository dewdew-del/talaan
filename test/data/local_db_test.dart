import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talaan/data/local_db.dart';
import 'package:talaan/data/sync_pull.dart';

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

Map<String, dynamic> _remoteBorrow(String id) => {
  'id': id,
  'borrower_id': 'ana',
  'title': 'Remote title',
  'requested_at': '2026-11-22T08:00:00+00:00',
  'handed_over_at': '2026-11-22T08:01:00+00:00',
  'handed_over_by': 'joy',
  'photo_path': null,
  'status': 'open',
};

void main() {
  signOutTests();
  late LocalDb db;
  setUp(() => db = LocalDb(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('an unreturned item on an open borrow is out', () async {
    await db.putBorrow(_borrow('b1'), ['cam']);
    expect(await db.watchOutItemIds().first, {'cam'});
  });

  test('putBorrow twice with the same ID keeps one borrow', () async {
    await db.putBorrow(_borrow('b1'), ['cam']);
    await db.putBorrow(_borrow('b1'), ['cam']);
    expect((await db.watchOpenBorrows().first).single.items, hasLength(1));
  });

  test('returning an item takes it off the out list; the borrow stays open', () async {
    await db.putBorrow(_borrow('b1'), ['cam', 'lens']);
    await db.returnItem(borrowId: 'b1', equipmentId: 'cam', at: _t, by: 'joy', condition: 'ok');
    expect(await db.watchOutItemIds().first, {'lens'});
    expect(await db.watchOpenBorrows().first, hasLength(1));
  });

  test('returning the last item closes the borrow', () async {
    await db.putBorrow(_borrow('b1'), ['cam', 'lens']);
    await db.returnItem(borrowId: 'b1', equipmentId: 'cam', at: _t, by: 'joy', condition: 'ok');
    await db.returnItem(
      borrowId: 'b1',
      equipmentId: 'lens',
      at: _t,
      by: 'joy',
      condition: 'damaged',
      note: 'scratch',
    );
    expect(await db.watchOpenBorrows().first, isEmpty);
    expect(await db.watchOutItemIds().first, isEmpty);
    final b = await (db.select(db.borrows)..where((t) => t.id.equals('b1'))).getSingle();
    expect(b.status, 'closed');
  });

  test('pull adds items other people have out (from the RPC), not ones known locally', () async {
    await db.applyPull(
      equipment: [],
      borrows: [_remoteBorrow('b1')],
      borrowItems: [
        {'borrow_id': 'b1', 'equipment_id': 'cam', 'returned_at': null},
      ],
      profiles: [],
      outIds: ['cam', 'tripod'],
    );
    expect(await db.watchOutItemIds().first, {'cam', 'tripod'});
    // An admin returns the cam offline: it must not stay "out" through the RPC cache.
    await db.returnItem(borrowId: 'b1', equipmentId: 'cam', at: _t, by: 'joy', condition: 'ok');
    expect(await db.watchOutItemIds().first, {'tripod'});
  });

  test('pull does not overwrite a borrow that still waits in the outbox', () async {
    await db.putBorrow(_borrow('b1'), ['cam']);
    await db.returnItem(borrowId: 'b1', equipmentId: 'cam', at: _t, by: 'joy', condition: 'ok');
    await db.into(db.outbox).insert(OutboxCompanion.insert(kind: 'return', borrowId: 'b1', payload: '{}'));
    await db.applyPull(
      equipment: [],
      borrows: [_remoteBorrow('b1')],
      borrowItems: [
        {'borrow_id': 'b1', 'equipment_id': 'cam', 'returned_at': null},
      ],
      profiles: [],
      outIds: [],
    );
    final b = await (db.select(db.borrows)..where((t) => t.id.equals('b1'))).getSingle();
    expect(b.status, 'closed');
    expect(b.title, 'Intramurals Day 2');
  });

  test('pull upserts equipment by ID', () async {
    Map<String, dynamic> cam(String status) => {
      'id': 'cam',
      'name': 'Canon 80D',
      'category': 'Camera',
      'photo_path': null,
      'status': status,
    };
    await db.applyPull(equipment: [cam('available')], borrows: [], borrowItems: [], profiles: [], outIds: []);
    await db.applyPull(equipment: [cam('repair')], borrows: [], borrowItems: [], profiles: [], outIds: []);
    final rows = await db.watchEquipment().first;
    expect(rows.single.status, 'repair');
    expect(rows.single.name, 'Canon 80D');
    expect(rows.single.category, 'Camera');
    expect(await db.select(db.outbox).get(), isEmpty, reason: 'pull never touches the outbox');
  });
}

void signOutTests() {
  test('clearing on sign-out drops synced rows but keeps unsent outbox entries', () async {
    final db = LocalDb(NativeDatabase.memory());
    addTearDown(db.close);
    await db.applyPull(
      equipment: [
        {'id': 'cam', 'name': 'Canon 80D', 'status': 'available'},
      ],
      borrows: [_remoteBorrow('b1')],
      borrowItems: [
        {'borrow_id': 'b1', 'equipment_id': 'cam'},
      ],
      profiles: [
        {'id': 'ana', 'email': 'ana@bisu.edu.ph', 'role': 'borrower', 'status': 'approved'},
      ],
      outIds: ['tripod'],
    );
    await db.into(db.outbox).insert(OutboxCompanion.insert(kind: 'borrow', borrowId: 'b2', payload: '{}'));
    await db.clearUserData();
    expect(await db.watchAllBorrows().first, isEmpty);
    expect(await db.watchEquipment().first, isEmpty);
    expect(await db.watchProfiles().first, isEmpty);
    expect(await db.watchOutItemIds().first, isEmpty);
    expect(await db.select(db.outbox).get(), hasLength(1));
  });

  test('RPC out IDs are read whether PostgREST sends bare values or objects', () {
    expect(outIdsFrom(['a', 'b']), ['a', 'b']);
    expect(
      outIdsFrom([
        {'out_equipment_ids': 'a'},
      ]),
      ['a'],
    );
    expect(outIdsFrom(null), isEmpty);
  });
}
