import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_repository.dart';
import '../data/storage_urls.dart';
import '../theme.dart';
import '../widgets/photos.dart';

/// Profile: change or remove the photo, sign out. Photo changes need internet.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _busy = false;

  Future<void> _change(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, preferredCameraDevice: CameraDevice.front);
    if (picked == null) return;
    // About 50 KB: a 256 px JPEG (spec §9). Shown cropped to a circle, so it isn't cut square here.
    final bytes = await FlutterImageCompress.compressWithFile(
      picked.path,
      minWidth: 256,
      minHeight: 256,
      quality: 70,
    );
    if (bytes == null) return _fail();
    await _save((storage, path) async {
      await storage.uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
      );
      return path;
    });
  }

  Future<void> _remove() => _save((storage, path) async {
    await storage.remove([path]);
    return null;
  });

  /// Runs the Storage step, then points profiles.avatar_path at the result.
  Future<void> _save(Future<String?> Function(StorageFileApi storage, String path) step) async {
    final me = ref.read(authRepositoryProvider).profile!;
    final path = '${me.id}.jpg'; // avatars/<uid>.jpg: the only file this user may write
    final client = Supabase.instance.client;
    setState(() => _busy = true);
    try {
      final newPath = await step(client.storage.from('avatars'), path);
      await client.from('profiles').update({'avatar_path': newPath}).eq('id', me.id);
      ref.invalidate(signedUrlProvider(('avatars', path)));
      ref.invalidate(gateProvider); // reloads the profile
    } catch (_) {
      _fail();
    }
    if (mounted) setState(() => _busy = false);
  }

  void _fail() {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Needs internet. Try again when online.')));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(gateProvider); // rebuild when the profile reloads
    final me = ref.read(authRepositoryProvider).profile!;
    final name = me.fullName ?? me.email;
    return Scaffold(
      appBar: Navigator.of(context).canPop() ? AppBar() : null, // opened from the admin top bar
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Profile',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 24),
            Center(
              child: Stack(
                children: [
                  PersonAvatar(name: name, avatarPath: me.avatarPath, size: 104),
                  if (_busy) const Positioned.fill(child: Center(child: CircularProgressIndicator())),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ),
            Center(
              child: Text(me.email, style: const TextStyle(fontSize: 14, color: TalaanColors.muted)),
            ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  _action(Icons.photo_camera_outlined, 'Take a new photo', () => _change(ImageSource.camera)),
                  const Divider(),
                  _action(Icons.image_outlined, 'Choose from gallery', () => _change(ImageSource.gallery)),
                  if (me.avatarPath != null) ...[
                    const Divider(),
                    _action(Icons.delete_outline, 'Remove photo', _remove, color: TalaanColors.late),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () {
                // Leave pushed screens first, so nothing reads the profile after it is gone.
                Navigator.of(context).popUntil((r) => r.isFirst);
                ref.read(authRepositoryProvider).signOut();
              },
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap, {Color color = TalaanColors.text}) =>
      ListTile(
        enabled: !_busy,
        leading: Icon(icon, color: color == TalaanColors.text ? TalaanColors.muted : color),
        title: Text(label, style: TextStyle(fontSize: 15, color: color)),
        onTap: onTap,
      );
}
