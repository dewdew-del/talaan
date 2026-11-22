import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'local_db.g.dart';

// Mirrors of the Supabase tables (spec §9). Column names match Postgres, and
// build.yaml makes them the JSON keys, so a Supabase row maps straight in.

@DataClassName('ProfileRow')
class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get fullName => text().nullable()();
  TextColumn get avatarPath => text().nullable()();
  TextColumn get role => text()();
  TextColumn get status => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EquipmentRow')
class Equipment extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get category => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get status => text()(); // available | repair | retired
  @override
  Set<Column> get primaryKey => {id};
}

class Borrows extends Table {
  TextColumn get id => text()();
  TextColumn get borrowerId => text()();
  TextColumn get title => text()();
  DateTimeColumn get requestedAt => dateTime()();
  DateTimeColumn get handedOverAt => dateTime()();
  TextColumn get handedOverBy => text()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get status => text()(); // open | closed
  @override
  Set<Column> get primaryKey => {id};
}

class BorrowItems extends Table {
  TextColumn get borrowId => text()();
  TextColumn get equipmentId => text()();
  DateTimeColumn get returnedAt => dateTime().nullable()();
  TextColumn get returnedTo => text().nullable()();
  TextColumn get condition => text().nullable()(); // ok | damaged | missing_parts
  TextColumn get note => text().nullable()();
  @override
  Set<Column> get primaryKey => {borrowId, equipmentId};
}

/// Items the server says are out on borrows this phone can't see (other people's).
class OutCache extends Table {
  TextColumn get equipmentId => text()();
  @override
  Set<Column> get primaryKey => {equipmentId};
}

/// Writes waiting to reach Supabase (Task 6).
@DataClassName('OutboxEntry')
class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()(); // borrow | return
  TextColumn get borrowId => text()();
  TextColumn get payload => text()(); // JSON
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// A borrow with its items (open, or closed in watchAllBorrows).
class OpenBorrow {
  OpenBorrow(this.borrow, this.items);
  final Borrow borrow;
  final List<BorrowItem> items;
}

const _outSql = '''
select bi.equipment_id as id from borrow_items bi join borrows b on b.id = bi.borrow_id
where bi.returned_at is null and b.status = 'open'
''';

@DriftDatabase(tables: [Profiles, Equipment, Borrows, BorrowItems, OutCache, Outbox])
class LocalDb extends _$LocalDb {
  LocalDb(super.e);
  LocalDb.open() : this(driftDatabase(name: 'talaan'));

  @override
  int get schemaVersion => 1;

  Stream<List<EquipmentRow>> watchEquipment() =>
      (select(equipment)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();

  Stream<List<ProfileRow>> watchProfiles() =>
      (select(profiles)..orderBy([(t) => OrderingTerm.asc(t.fullName)])).watch();

  /// Out = unreturned item on an open local borrow, or listed by the server's RPC.
  Stream<Set<String>> watchOutItemIds() => customSelect(
    '$_outSql union select equipment_id from out_cache',
    readsFrom: {borrowItems, borrows, outCache},
  ).watch().map((rows) => rows.map((r) => r.read<String>('id')).toSet());

  /// Open borrows, oldest first (overdue ones on top).
  Stream<List<OpenBorrow>> watchOpenBorrows() =>
      _watchBorrows(borrows.status.equals('open'), OrderingMode.asc);

  /// Every borrow this phone knows, newest first (a borrower only gets their own).
  Stream<List<OpenBorrow>> watchAllBorrows() => _watchBorrows(null, OrderingMode.desc);

  Stream<List<OpenBorrow>> _watchBorrows(Expression<bool>? filter, OrderingMode order) {
    final q = select(borrows).join([innerJoin(borrowItems, borrowItems.borrowId.equalsExp(borrows.id))])
      ..orderBy([OrderingTerm(expression: borrows.handedOverAt, mode: order)]);
    if (filter != null) q.where(filter);
    return q.watch().map((rows) {
      final byId = <String, OpenBorrow>{};
      for (final r in rows) {
        final b = r.readTable(borrows);
        byId.putIfAbsent(b.id, () => OpenBorrow(b, [])).items.add(r.readTable(borrowItems));
      }
      return byId.values.toList();
    });
  }

  /// Saves a handover. Same borrow ID again is a no-op (the QR was scanned twice).
  Future<void> putBorrow(Borrow b, List<String> itemIds) => transaction(() async {
    await into(borrows).insert(b, mode: InsertMode.insertOrIgnore);
    for (final id in itemIds) {
      await into(borrowItems).insert(
        BorrowItemsCompanion.insert(borrowId: b.id, equipmentId: id),
        mode: InsertMode.insertOrIgnore,
      );
    }
  });

  /// Marks one item back; closes the borrow when nothing is left out.
  Future<void> returnItem({
    required String borrowId,
    required String equipmentId,
    required DateTime at,
    required String by,
    required String condition,
    String? note,
  }) => transaction(() async {
    await (update(
      borrowItems,
    )..where((t) => t.borrowId.equals(borrowId) & t.equipmentId.equals(equipmentId))).write(
      BorrowItemsCompanion(
        returnedAt: Value(at),
        returnedTo: Value(by),
        condition: Value(condition),
        note: Value(note),
      ),
    );
    final stillOut = await (select(
      borrowItems,
    )..where((t) => t.borrowId.equals(borrowId) & t.returnedAt.isNull())).get();
    if (stillOut.isEmpty) {
      await (update(
        borrows,
      )..where((t) => t.id.equals(borrowId))).write(const BorrowsCompanion(status: Value('closed')));
    }
  });

  /// Upserts server rows by ID. Borrows still waiting in the outbox keep their
  /// local version, so an unsent return isn't undone by an older server copy.
  /// On sign-out: forget everything synced for that user, so the next person on this
  /// phone sees only their own rows. Unsent outbox entries stay and upload when their
  /// admin signs in again.
  Future<void> clearUserData() => transaction(() async {
    for (final TableInfo t in [borrowItems, borrows, equipment, profiles, outCache]) {
      await delete(t).go();
    }
  });

  Future<void> applyPull({
    required List<Map<String, dynamic>> equipment,
    required List<Map<String, dynamic>> borrows,
    required List<Map<String, dynamic>> borrowItems,
    required List<Map<String, dynamic>> profiles,
    required List<String> outIds,
  }) => transaction(() async {
    final pending = (await select(outbox).get()).map((e) => e.borrowId).toSet();
    await batch((b) {
      b.insertAllOnConflictUpdate(this.equipment, equipment.map(EquipmentRow.fromJson));
      b.insertAllOnConflictUpdate(this.profiles, profiles.map(ProfileRow.fromJson));
      b.insertAllOnConflictUpdate(
        this.borrows,
        borrows.map(Borrow.fromJson).where((x) => !pending.contains(x.id)),
      );
      b.insertAllOnConflictUpdate(
        this.borrowItems,
        borrowItems.map(BorrowItem.fromJson).where((x) => !pending.contains(x.borrowId)),
      );
    });
    // Keep only the out items this phone can't explain from its own rows; otherwise a
    // local return would stay "out" through the cache until the next pull.
    final localOut = (await customSelect(_outSql).get()).map((r) => r.read<String>('id')).toSet();
    await delete(outCache).go();
    await batch(
      (b) => b.insertAll(outCache, [
        for (final id in outIds)
          if (!localOut.contains(id)) OutCacheCompanion.insert(equipmentId: id),
      ]),
    );
  });
}

final localDbProvider = Provider<LocalDb>((ref) {
  final db = LocalDb.open();
  ref.onDispose(db.close);
  return db;
});

final equipmentProvider = StreamProvider((ref) => ref.watch(localDbProvider).watchEquipment());
final outItemIdsProvider = StreamProvider((ref) => ref.watch(localDbProvider).watchOutItemIds());
final openBorrowsProvider = StreamProvider((ref) => ref.watch(localDbProvider).watchOpenBorrows());
final allBorrowsProvider = StreamProvider((ref) => ref.watch(localDbProvider).watchAllBorrows());
final profilesProvider = StreamProvider((ref) => ref.watch(localDbProvider).watchProfiles());
