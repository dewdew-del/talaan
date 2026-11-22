import 'dart:convert';

/// A QR stops working this long after the borrower makes it (spec §6.1).
const qrLifetime = Duration(minutes: 10);

class BorrowRequest {
  const BorrowRequest({
    required this.id,
    required this.borrowerId,
    required this.title,
    required this.itemIds,
    required this.createdAt,
  });

  final String id; // becomes borrows.id
  final String borrowerId;
  final String title;
  final List<String> itemIds;
  final DateTime createdAt;
}

class QrExpired implements Exception {}

class QrInvalid implements Exception {}

/// Compact JSON with a version field, base64url so it is plain QR text.
String encodeRequest(BorrowRequest r) => base64Url.encode(
  utf8.encode(
    jsonEncode({
      'v': 1,
      'i': r.id,
      'b': r.borrowerId,
      't': r.title,
      'e': r.itemIds,
      'c': r.createdAt.toUtc().millisecondsSinceEpoch,
    }),
  ),
);

final _uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');

/// The QR is untrusted input: anything that would fail later on the server
/// (bad UUIDs, blank title, duplicate items) is rejected here, so it never
/// reaches the outbox and gets stuck there.
BorrowRequest decodeRequest(String raw, {required DateTime now}) {
  final BorrowRequest r;
  try {
    final m =
        jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(raw.trim())))) as Map<String, dynamic>;
    if (m['v'] != 1) throw QrInvalid();
    r = BorrowRequest(
      id: m['i'] as String,
      borrowerId: m['b'] as String,
      title: (m['t'] as String).trim(),
      itemIds: (m['e'] as List).cast<String>().toList(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(m['c'] as int, isUtc: true),
    );
  } on QrInvalid {
    rethrow;
  } catch (_) {
    throw QrInvalid(); // not base64, not JSON, or a field of the wrong type
  }
  final ids = [r.id, r.borrowerId, ...r.itemIds];
  if (r.title.isEmpty ||
      r.itemIds.isEmpty ||
      r.itemIds.toSet().length != r.itemIds.length ||
      !ids.every(_uuid.hasMatch)) {
    throw QrInvalid();
  }
  // Both directions: a phone with its clock set ahead must not make a QR that lasts for days.
  if (now.difference(r.createdAt).abs() > qrLifetime) throw QrExpired();
  return r;
}
