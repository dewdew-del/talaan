import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../auth/auth_repository.dart';
import '../borrow/qr_payload.dart';
import '../data/local_db.dart';
import '../data/sync.dart';
import '../theme.dart';
import '../widgets/photos.dart';
import '../widgets/ui.dart';
import 'qr_screen.dart';

/// Mockup 2: search, 2-column photo grid, event title, Continue.
class EquipmentGridScreen extends ConsumerStatefulWidget {
  const EquipmentGridScreen({super.key});

  @override
  ConsumerState<EquipmentGridScreen> createState() => _EquipmentGridScreenState();
}

class _EquipmentGridScreenState extends ConsumerState<EquipmentGridScreen> {
  final _picked = <String>{};
  final _title = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(equipmentProvider).value ?? const <EquipmentRow>[];
    final out = ref.watch(outItemIdsProvider).value ?? const <String>{};
    bool free(EquipmentRow e) => e.status == 'available' && !out.contains(e.id);

    final items = all
        .where((e) => e.status != 'retired')
        .where((e) => e.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    // An item that went out after being picked no longer counts.
    final picked = all.where((e) => _picked.contains(e.id) && free(e)).toList();
    final n = picked.length;
    final ready = n > 0 && _title.text.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'New borrow',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: talaanField('Search equipment', icon: Icons.search),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(syncProvider).run(),
                child: all.isEmpty && ref.watch(firstSyncProvider).isLoading
                    ? const SkeletonGrid()
                    : items.isEmpty
                    ? ListView(
                        children: [
                          EmptyState(
                            icon: Icons.search_off,
                            title: _query.isEmpty ? 'No equipment yet' : 'No match for "$_query"',
                            hint: _query.isEmpty ? 'Ask an admin to add the gear.' : null,
                          ),
                        ],
                      )
                    : GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.95,
                        ),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final e = items[i];
                          return _ItemCard(
                            item: e,
                            out: out.contains(e.id),
                            picked: _picked.contains(e.id) && free(e),
                            onTap: free(e)
                                ? () {
                                    HapticFeedback.selectionClick();
                                    setState(
                                      () => _picked.contains(e.id) ? _picked.remove(e.id) : _picked.add(e.id),
                                    );
                                  }
                                : null,
                          );
                        },
                      ),
              ),
            ),
            Container(
              color: TalaanColors.card,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  TextField(
                    controller: _title,
                    onChanged: (_) => setState(() {}),
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 80,
                    decoration: talaanField('Event or purpose').copyWith(counterText: ''),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: ready ? () => _continue(picked) : null,
                    child: Text(n == 0 ? 'Continue' : 'Continue with $n ${n == 1 ? 'item' : 'items'}'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _continue(List<EquipmentRow> picked) {
    final me = ref.read(authRepositoryProvider).profile!;
    final request = BorrowRequest(
      id: const Uuid().v4(),
      borrowerId: me.id,
      title: _title.text.trim(),
      itemIds: [for (final e in picked) e.id],
      createdAt: DateTime.now().toUtc(),
    );
    // Drop the keyboard so it doesn't pop back over the tabs when the user returns.
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QrScreen(request: request, itemNames: [for (final e in picked) e.name]),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.out, required this.picked, this.onTap});

  final EquipmentRow item;
  final bool out;
  final bool picked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (tag, dot) = item.status == 'repair'
        ? ('In repair', TalaanColors.faint)
        : out
        ? ('Out', TalaanColors.faint)
        : ('Available', const Color(0xFF12B76A));
    return Semantics(
      button: true,
      selected: picked,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: picked ? TalaanColors.tint : TalaanColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: picked ? TalaanColors.blue : Colors.transparent, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      EquipmentPhoto(
                        path: item.photoPath,
                        width: double.infinity,
                        height: double.infinity,
                        radius: 10,
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: AnimatedScale(
                          scale: picked ? 1 : 0,
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutBack,
                          child: const CircleAvatar(
                            radius: 11,
                            backgroundColor: TalaanColors.blue,
                            child: Icon(Icons.check, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(tag, style: const TextStyle(fontSize: 12, color: TalaanColors.muted)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
