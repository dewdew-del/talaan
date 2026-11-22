import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talaan/admin/on_loan_screen.dart';
import 'package:talaan/data/local_db.dart';
import 'package:talaan/data/outbox.dart';

final _now = DateTime.utc(2026, 11, 22, 12);

EquipmentRow _e(String id, {String status = 'available'}) => EquipmentRow(id: id, name: id, status: status);

Borrow _b(String id, DateTime at) => Borrow(
  id: id,
  borrowerId: 'ana',
  title: id,
  requestedAt: at,
  handedOverAt: at,
  handedOverBy: 'joy',
  status: 'open',
);

OpenBorrow _open(String id, DateTime at, List<String> items) =>
    OpenBorrow(_b(id, at), [for (final i in items) BorrowItem(borrowId: id, equipmentId: i)]);

void main() {
  final equipment = [_e('a'), _e('b'), _e('c'), _e('d', status: 'repair'), _e('e', status: 'retired')];
  final open = [
    _open('old', _now.subtract(const Duration(hours: 30)), ['a']),
    _open('new', _now.subtract(const Duration(hours: 1)), ['b']),
  ];

  test('Out, Late, In and Repair add up to all non-retired equipment', () {
    final s = summarize(equipment, open, {'a', 'b'}, _now);
    expect((s.out, s.late, s.inCount, s.repair), (1, 1, 1, 1));
    expect(s.out + s.late + s.inCount + s.repair, 4);
    expect(s.inItems.map((e) => e.id), ['c']);
    expect(s.repairItems.map((e) => e.id), ['d']);
  });

  test('a borrow older than 24h is listed under Overdue, a newer one under Out', () {
    final s = summarize(equipment, open, {'a', 'b'}, _now);
    expect(s.overdue.map((b) => b.borrow.id), ['old']);
    expect(s.current.map((b) => b.borrow.id), ['new']);
  });

  test('an item out on a borrow this phone cannot see counts as Out, never Late', () {
    final s = summarize(equipment, const [], {'c'}, _now);
    expect((s.out, s.late, s.inCount), (1, 0, 2));
  });

  test('returning the last item closes the borrow and the items count as In again', () async {
    final db = LocalDb(NativeDatabase.memory());
    final dir = await Directory.systemTemp.createTemp('talaan_onloan');
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    final photo = await File('${dir.path}/p.jpg').writeAsBytes([1]);
    await enqueueBorrow(
      db,
      _b('x', _now.subtract(const Duration(hours: 30))),
      ['a', 'b'],
      photo,
      photoDir: dir,
    );

    var s = summarize(equipment, await db.watchOpenBorrows().first, await db.watchOutItemIds().first, _now);
    expect(s.late, 2);

    await enqueueReturn(db, 'x', 'a', Condition.ok, null, by: 'joy');
    s = summarize(equipment, await db.watchOpenBorrows().first, await db.watchOutItemIds().first, _now);
    expect((s.late, s.inCount), (1, 2));
    expect(s.overdue.single.borrow.id, 'x', reason: 'still open while one item is out');

    await enqueueReturn(db, 'x', 'b', Condition.damaged, 'cracked hood', by: 'joy');
    expect(await db.watchOpenBorrows().first, isEmpty);
    s = summarize(equipment, await db.watchOpenBorrows().first, await db.watchOutItemIds().first, _now);
    expect((s.out, s.late, s.inCount, s.repair), (0, 0, 3, 1));
    expect(s.overdue, isEmpty);
  });
}
