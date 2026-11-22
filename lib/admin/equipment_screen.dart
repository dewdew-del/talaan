import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../data/local_db.dart';
import '../data/storage_urls.dart';
import '../data/sync.dart';
import '../theme.dart';
import '../widgets/online.dart';
import '../widgets/photos.dart';

/// All equipment with status; add or edit (online only).
class EquipmentScreen extends ConsumerWidget {
  const EquipmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(equipmentProvider).value ?? const <EquipmentRow>[];
    void open([EquipmentRow? e]) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => EquipmentFormScreen(item: e)));

    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider).run(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Equipment',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              OutlinedButton.icon(
                onPressed: open,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(
                child: Text('No equipment yet', style: TextStyle(color: TalaanColors.muted)),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final (n, e) in items.indexed) ...[
                    if (n > 0) const Divider(),
                    ListTile(
                      onTap: () => open(e),
                      leading: EquipmentPhoto(path: e.photoPath, width: 44, height: 44),
                      title: Text(
                        e.name,
                        style: TextStyle(
                          color: e.status == 'retired' ? TalaanColors.muted : TalaanColors.text,
                        ),
                      ),
                      subtitle: Text(
                        [if (e.category != null) e.category!, _statusLabel(e.status)].join(' · '),
                        style: const TextStyle(fontSize: 13, color: TalaanColors.muted),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: TalaanColors.muted),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _statusLabel(String s) => switch (s) {
  'repair' => 'In repair',
  'retired' => 'Retired',
  _ => 'Available',
};

class EquipmentFormScreen extends ConsumerStatefulWidget {
  const EquipmentFormScreen({super.key, this.item});

  final EquipmentRow? item; // null = new

  @override
  ConsumerState<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends ConsumerState<EquipmentFormScreen> {
  late final _name = TextEditingController(text: widget.item?.name);
  late final _category = TextEditingController(text: widget.item?.category);
  late String _status = widget.item?.status ?? 'available';
  XFile? _photo;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, maxHeight: 800);
    if (f != null) setState(() => _photo = f);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    setState(() => _busy = true);
    final id = widget.item?.id ?? const Uuid().v4();
    var photoPath = widget.item?.photoPath;
    final client = Supabase.instance.client;
    final ok = await runOnline(context, () async {
      if (_photo != null) {
        final png = _photo!.path.toLowerCase().endsWith('.png');
        final path = '$id.${png ? 'png' : 'jpg'}';
        await client.storage
            .from('equipment-photos')
            .uploadBinary(
              path,
              await _photo!.readAsBytes(),
              fileOptions: FileOptions(upsert: true, contentType: png ? 'image/png' : 'image/jpeg'),
            );
        photoPath = path;
        ref.invalidate(signedUrlProvider(('equipment-photos', path)));
      }
      final category = _category.text.trim();
      await client.from('equipment').upsert({
        'id': id,
        'name': name,
        'category': category.isEmpty ? null : category,
        'photo_path': photoPath,
        'status': _status,
      });
      await ref.read(syncProvider).run();
    });
    if (!mounted) return;
    if (ok) return Navigator.of(context).pop();
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(6));
    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? 'Add equipment' : 'Edit equipment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: InkWell(
              onTap: _busy ? null : _pick,
              borderRadius: BorderRadius.circular(8),
              child: _photo != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(_photo!.path), width: 160, height: 160, fit: BoxFit.contain),
                    )
                  : EquipmentPhoto(path: widget.item?.photoPath, width: 160, height: 160),
            ),
          ),
          Center(
            child: TextButton(onPressed: _busy ? null : _pick, child: const Text('Choose photo (PNG)')),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: 'Name', border: border),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _category,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: 'Category (optional)', border: border),
          ),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'available', label: Text('Available')),
              ButtonSegment(value: 'repair', label: Text('In repair')),
              ButtonSegment(value: 'retired', label: Text('Retired')),
            ],
            selected: {_status},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _status = s.first),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy || _name.text.trim().isEmpty ? null : _save,
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Save'),
          ),
        ],
      ),
    );
  }
}
