import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_repository.dart';
import '../borrow/availability.dart';
import '../data/local_db.dart';
import '../data/outbox.dart';
import '../data/storage_urls.dart';
import '../data/sync.dart';
import '../theme.dart';
import '../widgets/format.dart';
import '../widgets/ui.dart';
import '../widgets/photos.dart';

// autoDispose: re-checked each time the screen opens, since the file is deleted after upload.
final _pendingPhotoProvider = FutureProvider.autoDispose.family<File?, String>((ref, id) => pendingPhoto(id));

/// Mockup 6: handover photo and per-item Returned.
class BorrowDetailScreen extends ConsumerWidget {
  const BorrowDetailScreen({super.key, required this.borrowId});

  final String borrowId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = (ref.watch(allBorrowsProvider).value ?? const <OpenBorrow>[])
        .where((x) => x.borrow.id == borrowId)
        .firstOrNull;
    if (b == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Padding(padding: EdgeInsets.all(16), child: SkeletonList(rows: 2)),
      );
    }
    final equipment = {for (final e in ref.watch(equipmentProvider).value ?? const <EquipmentRow>[]) e.id: e};
    final people = {for (final p in ref.watch(profilesProvider).value ?? const <ProfileRow>[]) p.id: p};
    final person = people[b.borrow.borrowerId];
    final admin = people[b.borrow.handedOverBy];
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(
            b.borrow.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            person?.fullName ?? person?.email ?? 'Unknown',
            style: const TextStyle(fontSize: 14, color: TalaanColors.muted),
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HandoverPhoto(borrow: b.borrow),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Text(
                    [
                      shortDateTime(b.borrow.handedOverAt),
                      if (admin != null) 'by ${admin.fullName ?? admin.email}',
                    ].join(' · '),
                    style: const TextStyle(fontSize: 13, color: TalaanColors.muted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(14, 12, 14, 4),
                  child: Text('Items', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ),
                for (final i in b.items) ...[
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      children: [
                        EquipmentPhoto(path: equipment[i.equipmentId]?.photoPath, width: 48, height: 48),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                equipment[i.equipmentId]?.name ?? 'Unknown item',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                              ),
                              _itemState(i, b.borrow.handedOverAt, now),
                            ],
                          ),
                        ),
                        if (i.returnedAt == null)
                          OutlinedButton(
                            onPressed: () => _return(context, ref, i),
                            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36)),
                            child: const Text('Returned'),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemState(BorrowItem i, DateTime out, DateTime now) {
    const muted = TextStyle(fontSize: 13, color: TalaanColors.muted);
    if (i.returnedAt != null) {
      final cond = switch (i.condition) {
        'damaged' => ' · Damaged',
        'missing_parts' => ' · Missing parts',
        _ => '',
      };
      return Text(
        'Returned ${shortDate(i.returnedAt!)}$cond${i.note == null ? '' : ' · ${i.note}'}',
        style: muted,
      );
    }
    if (isOverdue(out, now)) {
      return Text(
        '${sinceLabel(out.add(overdueAfter), now)} late',
        style: const TextStyle(fontSize: 13, color: TalaanColors.late),
      );
    }
    return Text('Out since ${clockTime(out)}', style: muted);
  }

  Future<void> _return(BuildContext context, WidgetRef ref, BorrowItem item) async {
    final result = await showModalBottomSheet<(Condition, String?)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ReturnSheet(),
    );
    if (result == null) return;
    final admin = ref.read(authRepositoryProvider).profile!;
    await enqueueReturn(
      ref.read(localDbProvider),
      borrowId,
      item.equipmentId,
      result.$1,
      result.$2,
      by: admin.id,
    );
    if (context.mounted) toast(context, 'Marked returned');
    ref.read(syncProvider).run();
  }
}

class _HandoverPhoto extends ConsumerWidget {
  const _HandoverPhoto({required this.borrow});

  final Borrow borrow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const h = 220.0;
    final placeholder = Container(
      height: h,
      color: const Color(0xFFE9ECF2),
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, size: 48, color: Color(0xFF8D96A7)),
    );
    // Not uploaded yet: show the kept copy on this phone.
    final local = ref.watch(_pendingPhotoProvider(borrow.id)).value;
    if (local != null) {
      return Image.file(local, height: h, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder);
    }
    if (borrow.photoPath == null) return placeholder;
    final url = ref.watch(signedUrlProvider(('borrow-photos', borrow.photoPath!))).value;
    if (url == null) return placeholder;
    return Semantics(
      label: 'Handover photo',
      image: true,
      child: Image.network(url, height: h, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
    );
  }
}

class _ReturnSheet extends StatefulWidget {
  const _ReturnSheet();

  @override
  State<_ReturnSheet> createState() => _ReturnSheetState();
}

class _ReturnSheetState extends State<_ReturnSheet> {
  Condition _c = Condition.ok;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Condition', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        SegmentedButton<Condition>(
          segments: const [
            ButtonSegment(value: Condition.ok, label: Text('OK')),
            ButtonSegment(value: Condition.damaged, label: Text('Damaged')),
            ButtonSegment(value: Condition.missingParts, label: Text('Missing parts', softWrap: false)),
          ],
          selected: {_c},
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            selectedBackgroundColor: TalaanColors.tint,
            selectedForegroundColor: TalaanColors.tintInk,
            side: const BorderSide(color: Color(0xFFD1D5DB)),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          onSelectionChanged: (s) => setState(() => _c = s.first),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          decoration: const InputDecoration(hintText: 'Note (optional)'),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            final note = _note.text.trim();
            Navigator.of(context).pop((_c, note.isEmpty ? null : note));
          },
          child: const Text('Mark returned'),
        ),
      ],
    ),
  );
}
