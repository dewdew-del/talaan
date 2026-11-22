import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talaan/admin/people_screen.dart';
import 'package:talaan/data/local_db.dart';

ProfileRow _p(String id, String status) =>
    ProfileRow(id: id, email: '$id@bisu.edu.ph', role: 'borrower', status: status);

Future<void> _pump(WidgetTester t, List<ProfileRow> people) async {
  await t.pumpWidget(
    ProviderScope(
      overrides: [profilesProvider.overrideWith((ref) => Stream.value(people))],
      child: const MaterialApp(home: Scaffold(body: PeopleNavIcon())),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('the People badge shows the pending count', (t) async {
    await _pump(t, [_p('a', 'pending'), _p('b', 'pending'), _p('c', 'approved'), _p('d', 'deactivated')]);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('no badge when nobody is pending', (t) async {
    await _pump(t, [_p('c', 'approved')]);
    expect(find.text('0'), findsNothing);
    expect(
      find.byType(Badge).evaluate().single.widget,
      isA<Badge>().having((b) => b.isLabelVisible, 'visible', false),
    );
  });
}
