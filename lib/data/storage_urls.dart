import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A signed URL for a private Storage file, or null when offline.
// shortcut: photos show only online (Image.network memory cache); download them into
// app storage during pull if offline photos turn out to matter.
final signedUrlProvider = FutureProvider.family<String?, (String, String)>((ref, key) async {
  final (bucket, path) = key;
  try {
    return await Supabase.instance.client.storage.from(bucket).createSignedUrl(path, 60 * 60 * 24);
  } catch (_) {
    return null;
  }
});
