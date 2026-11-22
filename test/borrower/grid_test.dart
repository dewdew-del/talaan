import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talaan/borrower/equipment_grid_screen.dart';
import 'package:talaan/data/local_db.dart';

EquipmentRow _item(String id, String name, {String status = 'available'}) =>
    EquipmentRow(id: id, name: name, status: status);

Future<void> _pump(WidgetTester t) async {
  // A tall phone screen, so every grid row is built.
  t.view.physicalSize = const Size(400, 1000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        equipmentProvider.overrideWith(
          (ref) => Stream.value([
            _item('a', 'Canon 80D'),
            _item('b', 'Sony A6400'),
            _item('c', 'Godox flash', status: 'repair'),
            _item('d', 'Manfrotto tripod'),
            _item('e', 'Old lens', status: 'retired'),
          ]),
        ),
        outItemIdsProvider.overrideWith((ref) => Stream.value({'b'})),
      ],
      child: const MaterialApp(home: EquipmentGridScreen()),
    ),
  );
  await t.pumpAndSettle();
}

FilledButton _continue(WidgetTester t) => t.widget<FilledButton>(find.byType(FilledButton));

void main() {
  testWidgets('out and in-repair items cannot be picked; retired ones are hidden', (t) async {
    await _pump(t);
    expect(find.text('Old lens'), findsNothing);
    await t.tap(find.text('Sony A6400'));
    await t.tap(find.text('Godox flash'));
    await t.pump();
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('two picks show "Continue with 2 items"; it needs a title too', (t) async {
    await _pump(t);
    await t.tap(find.text('Canon 80D'));
    await t.tap(find.text('Manfrotto tripod'));
    await t.pump();
    expect(find.text('Continue with 2 items'), findsOneWidget);
    expect(_continue(t).onPressed, isNull, reason: 'no title yet');

    await t.enterText(find.byType(TextField).last, '   ');
    await t.pump();
    expect(_continue(t).onPressed, isNull, reason: 'blank title');

    await t.enterText(find.byType(TextField).last, 'Intramurals Day 2');
    await t.pump();
    expect(_continue(t).onPressed, isNotNull);
  });

  testWidgets('a title alone is not enough', (t) async {
    await _pump(t);
    await t.enterText(find.byType(TextField).last, 'Intramurals Day 2');
    await t.pump();
    expect(_continue(t).onPressed, isNull);
  });

  testWidgets('tapping a picked item again unpicks it', (t) async {
    await _pump(t);
    await t.tap(find.text('Canon 80D'));
    await t.pump();
    expect(find.text('Continue with 1 item'), findsOneWidget);
    await t.tap(find.text('Canon 80D'));
    await t.pump();
    expect(find.text('Continue'), findsOneWidget);
  });
}
