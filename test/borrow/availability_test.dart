import 'package:flutter_test/flutter_test.dart';
import 'package:talaan/borrow/availability.dart';

void main() {
  test('itemsAlreadyOut returns only the requested items that are out', () {
    expect(itemsAlreadyOut(['a', 'b'], {'b'}), {'b'});
    expect(itemsAlreadyOut(['a'], {'b'}), isEmpty);
  });

  test('overdue only after 24h', () {
    final t = DateTime.utc(2026, 11, 22, 8);
    expect(isOverdue(t, t.add(const Duration(hours: 24, seconds: 1))), isTrue);
    expect(isOverdue(t, t.add(const Duration(hours: 23))), isFalse);
  });
}
