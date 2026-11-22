import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:talaan/borrow/qr_payload.dart';

const _id = '11111111-1111-4111-8111-111111111111';
const _borrower = '22222222-2222-4222-8222-222222222222';
const _a = '33333333-3333-4333-8333-333333333333';
const _b = '44444444-4444-4444-8444-444444444444';

final _t = DateTime.utc(2026, 11, 22, 8, 0);

BorrowRequest _req({List<String> items = const [_a, _b], String title = 'Intramurals Day 2'}) =>
    BorrowRequest(id: _id, borrowerId: _borrower, title: title, itemIds: items, createdAt: _t);

String _raw(Map<String, Object?> m) => base64Url.encode(utf8.encode(jsonEncode(m)));

void main() {
  test('round-trip keeps every field', () {
    final r = decodeRequest(encodeRequest(_req()), now: _t.add(const Duration(minutes: 1)));
    expect(r.id, _id);
    expect(r.borrowerId, _borrower);
    expect(r.title, 'Intramurals Day 2');
    expect(r.itemIds, [_a, _b]);
    expect(r.createdAt, _t);
  });

  test('expired 10m + 1s after it was made', () {
    final raw = encodeRequest(_req());
    expect(
      () => decodeRequest(raw, now: _t.add(qrLifetime + const Duration(seconds: 1))),
      throwsA(isA<QrExpired>()),
    );
  });

  test('still valid at 9m59s', () {
    final raw = encodeRequest(_req());
    expect(decodeRequest(raw, now: _t.add(const Duration(minutes: 9, seconds: 59))).id, _id);
  });

  test('a QR dated far in the future (clock set ahead) counts as expired', () {
    final raw = encodeRequest(_req());
    expect(
      () => decodeRequest(raw, now: _t.subtract(const Duration(minutes: 11))),
      throwsA(isA<QrExpired>()),
    );
  });

  test('garbage is invalid', () {
    expect(() => decodeRequest('not a talaan qr', now: _t), throwsA(isA<QrInvalid>()));
    expect(() => decodeRequest(_raw({'hello': 1}), now: _t), throwsA(isA<QrInvalid>()));
  });

  test('no items is invalid', () {
    expect(() => decodeRequest(encodeRequest(_req(items: [])), now: _t), throwsA(isA<QrInvalid>()));
  });

  test('blank title, duplicate items, or non-UUID ids are invalid', () {
    expect(() => decodeRequest(encodeRequest(_req(title: '  ')), now: _t), throwsA(isA<QrInvalid>()));
    expect(() => decodeRequest(encodeRequest(_req(items: [_a, _a])), now: _t), throwsA(isA<QrInvalid>()));
    expect(() => decodeRequest(encodeRequest(_req(items: ['canon'])), now: _t), throwsA(isA<QrInvalid>()));
  });

  test('an unknown version is invalid', () {
    final m = jsonDecode(utf8.decode(base64Url.decode(encodeRequest(_req())))) as Map<String, Object?>;
    expect(() => decodeRequest(_raw({...m, 'v': 2}), now: _t), throwsA(isA<QrInvalid>()));
  });
}
