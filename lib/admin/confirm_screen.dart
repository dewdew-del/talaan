import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../auth/auth_repository.dart';
import '../theme.dart';
import '../widgets/photos.dart';
import 'handover_controller.dart';

/// Mockup 5: check borrower, event and items; Take photo; Retake or Save.
class ConfirmScreen extends ConsumerStatefulWidget {
  const ConfirmScreen({super.key, required this.scan});

  final ScanOk scan;

  @override
  ConsumerState<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends ConsumerState<ConfirmScreen> {
  File? _photo;
  bool _busy = false;

  Future<void> _takePhoto() async {
    final shot = await ImagePicker().pickImage(source: ImageSource.camera);
    if (shot == null) return;
    setState(() => _busy = true);
    // About 200 KB (spec §9): longest side ~1280 px, JPEG quality 70.
    final dir = await getTemporaryDirectory();
    final out = await FlutterImageCompress.compressAndGetFile(
      shot.path,
      '${dir.path}/handover_${widget.scan.request.id}.jpg',
      minWidth: 1280,
      minHeight: 1280,
      quality: 70,
    );
    if (!mounted) return;
    setState(() {
      _photo = out == null ? null : File(out.path);
      _busy = false;
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final admin = ref.read(authRepositoryProvider).profile!;
    try {
      await ref.read(handoverControllerProvider).save(widget.scan.request, _photo!, admin.id);
    } catch (e) {
      // e.g. phone storage full: say so and let the admin try again.
      debugPrint('Save failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save. Try again.')));
      setState(() => _busy = false);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Borrow saved')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scan;
    final name = s.borrower.fullName ?? s.borrower.email;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
        titleSpacing: 8,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            'Confirm',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  PersonAvatar(name: name, avatarPath: s.borrower.avatarPath, size: 50),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        Text(
                          s.borrower.email,
                          style: const TextStyle(fontSize: 13, color: TalaanColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Text('For', style: TextStyle(fontSize: 13, color: TalaanColors.muted)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          s.request.title,
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final e in s.items) ...[
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      children: [
                        EquipmentPhoto(path: e.photoPath, width: 48, height: 48),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            e.name,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                          ),
                        ),
                        _Pill(warn: s.warnings.contains(e.id)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (s.warnings.isNotEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'This phone shows an item as already out. Check it, or Cancel.',
                style: TextStyle(fontSize: 13, color: TalaanColors.late),
              ),
            ),
          if (_photo != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(_photo!, height: 260, fit: BoxFit.cover),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: _photo == null
              ? FilledButton.icon(
                  onPressed: _busy ? null : _takePhoto,
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: const Text('Take photo'),
                )
              : Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _busy ? null : _takePhoto,
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        child: const Text('Retake'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.warn});

  final bool warn;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: warn ? const Color(0xFFFDECEC) : TalaanColors.inBg,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      warn ? 'Shows as out' : 'In',
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: warn ? TalaanColors.late : TalaanColors.inInk,
      ),
    ),
  );
}
