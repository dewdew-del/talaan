import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_db.dart';
import '../data/sync.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/format.dart';
import '../widgets/photos.dart';
import 'borrow_detail_screen.dart';

/// Every borrow, newest first. Search by item, borrower or event; filter by day.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _query = '';
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final names = {
      for (final e in ref.watch(equipmentProvider).value ?? const <EquipmentRow>[]) e.id: e.name,
    };
    final people = {for (final p in ref.watch(profilesProvider).value ?? const <ProfileRow>[]) p.id: p};
    final q = _query.trim().toLowerCase();

    final rows = (ref.watch(allBorrowsProvider).value ?? const <OpenBorrow>[]).where((b) {
      final at = b.borrow.handedOverAt.toLocal();
      if (_day != null && !(at.year == _day!.year && at.month == _day!.month && at.day == _day!.day)) {
        return false;
      }
      if (q.isEmpty) return true;
      final p = people[b.borrow.borrowerId];
      final haystack = [
        b.borrow.title,
        p?.fullName ?? '',
        p?.email ?? '',
        for (final i in b.items) names[i.equipmentId] ?? '',
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'History',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: talaanField('Search item, borrower or event', icon: Icons.search),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _pickDay,
                icon: const Icon(Icons.calendar_today_outlined, size: 16),
                label: Text(_day == null ? 'Any date' : shortDate(_day!)),
              ),
              if (_day != null)
                TextButton(onPressed: () => setState(() => _day = null), child: const Text('Clear')),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (rows.isEmpty && ref.watch(firstSyncProvider).isLoading)
          const SkeletonList()
        else if (rows.isEmpty)
          EmptyState(
            icon: Icons.history,
            title: _query.isEmpty ? 'No borrows yet' : 'No match for "$_query"',
            hint: _query.isEmpty
                ? 'Handovers show up here once you scan a QR.'
                : 'Try an item, a name or an event.',
          )
        else
          Card(
            child: Column(
              children: [
                for (final (n, b) in rows.indexed) ...[
                  if (n > 0) const Divider(),
                  _HistoryRow(borrow: b, person: people[b.borrow.borrowerId], names: names),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _day ?? now,
      firstDate: DateTime(2026),
      lastDate: now,
    );
    if (d != null) setState(() => _day = d);
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.borrow, required this.person, required this.names});

  final OpenBorrow borrow;
  final ProfileRow? person;
  final Map<String, String> names;

  @override
  Widget build(BuildContext context) {
    final who = person?.fullName ?? person?.email ?? 'Unknown';
    final open = borrow.borrow.status == 'open';
    return InkWell(
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => BorrowDetailScreen(borrowId: borrow.borrow.id))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            PersonAvatar(name: who, avatarPath: person?.avatarPath),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$who · ${borrow.borrow.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    borrow.items.map((i) => names[i.equipmentId] ?? 'Unknown item').join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: TalaanColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(shortDate(borrow.borrow.handedOverAt), style: const TextStyle(fontSize: 13)),
                Text(
                  open ? 'Open' : 'Returned',
                  style: TextStyle(fontSize: 12, color: open ? TalaanColors.blue : TalaanColors.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
