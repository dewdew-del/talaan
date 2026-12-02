import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A signed URL for a private Storage file, or null when offline.
// shortcut: photos show only online (Image.network memory cache); download them into
// app storage during pull if offline photos turn out to matter.
final signedUrlProvider = FutureProvider.family<String?, (String, String)>((ref, key) async {
  final (bucket, path) = key;
  String? url;
  try {
    url = await Supabase.instance.client.storage.from(bucket).createSignedUrl(path, 60 * 60 * 24);
  } catch (_) {}
  // Links expire after 24 h; make a new one before that, or retry soon if this one failed.
  final t = Timer(url == null ? const Duration(minutes: 1) : const Duration(hours: 23), ref.invalidateSelf);
  ref.onDispose(t.cancel);
  return url;
});
