import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../borrow/availability.dart';
import '../data/local_db.dart';
import '../data/sync.dart';
import '../theme.dart';
import '../widgets/format.dart';
import '../widgets/photos.dart';
import 'borrow_detail_screen.dart';
import 'scan_screen.dart';

/// Chip counts and lists for the On loan tab. Out, Late, In and Repair don't
/// overlap, so they add up to every piece of equipment that isn't retired.
class OnLoanSummary {
  OnLoanSummary(this.overdue, this.current, this.inItems, this.repairItems, this.out, this.late);
  final List<OpenBorrow> overdue; // open borrows older than 24h with an item still out
  final List<OpenBorrow> current; // the other open borrows
  final List<EquipmentRow> inItems;
  final List<EquipmentRow> repairItems;
  final int out; // out, not late
  final int late;
  int get inCount => inItems.length;
  int get repair => repairItems.length;
}

OnLoanSummary summarize(
  List<EquipmentRow> equipment,
  List<OpenBorrow> open,
  Set<String> outIds,
  DateTime now,
) {
  bool stillOut(OpenBorrow b) => b.items.any((i) => i.returnedAt == null);
  final overdue = open.where((b) => stillOut(b) && isOverdue(b.borrow.handedOverAt, now)).toList();
  final current = open.where((b) => stillOut(b) && !overdue.contains(b)).toList();
  final lateIds = {
    for (final b in overdue)
      for (final i in b.items)
        if (i.returnedAt == null) i.equipmentId,
  };
  var out = 0, late = 0;
  final inItems = <EquipmentRow>[], repairItems = <EquipmentRow>[];
  for (final e in equipment) {
    if (outIds.contains(e.id)) {
      lateIds.contains(e.id) ? late++ : out++; // being out wins over any status
    } else if (e.status == 'repair') {
      repairItems.add(e);
    } else if (e.status == 'available') {
      inItems.add(e);
    }
  }
  return OnLoanSummary(overdue, current, inItems, repairItems, out, late);
}

enum _Filter { out, late, inStock, repair }

/// Mockup 4.
class OnLoanScreen extends ConsumerStatefulWidget {
  const OnLoanScreen({super.key});

  @override
  ConsumerState<OnLoanScreen> createState() => _OnLoanScreenState();
}

class _OnLoanScreenState extends ConsumerState<OnLoanScreen> {
  _Filter _filter = _Filter.out;

  @override
  Widget build(BuildContext context) {
    final equipment = ref.watch(equipmentProvider).value ?? const <EquipmentRow>[];
    final s = summarize(
      equipment,
      ref.watch(openBorrowsProvider).value ?? const [],
      ref.watch(outItemIdsProvider).value ?? const {},
      DateTime.now(),
    );
    final people = {for (final p in ref.watch(profilesProvider).value ?? const <ProfileRow>[]) p.id: p};
    final names = {for (final e in equipment) e.id: e.name};

    Widget borrows(String title, List<OpenBorrow> list, {required bool late}) => _Section(
      title: title,
      children: [
        for (final b in list)
          _BorrowRow(borrow: b, person: people[b.borrow.borrowerId], names: names, late: late),
      ],
    );

    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider).run(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'On loan',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          const ScanButton(),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _chip('Out', s.out, _Filter.out),
                _chip('Late', s.late, _Filter.late),
                _chip('In', s.inCount, _Filter.inStock),
                _chip('Repair', s.repair, _Filter.repair),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...switch (_filter) {
            _Filter.out => [
              if (s.overdue.isNotEmpty) borrows('Overdue', s.overdue, late: true),
              borrows('Out', s.current, late: false),
            ],
            _Filter.late => [borrows('Overdue', s.overdue, late: true)],
            _Filter.inStock => [_EquipmentList(title: 'In', items: s.inItems)],
            _Filter.repair => [_EquipmentList(title: 'Repair', items: s.repairItems)],
          },
        ],
      ),
    );
  }

  Widget _chip(String label, int n, _Filter f) {
    final sel = _filter == f;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        selected: sel,
        button: true,
        child: OutlinedButton(
          onPressed: () => setState(() => _filter = f),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            backgroundColor: sel ? TalaanColors.tint : TalaanColors.card,
            side: BorderSide(color: sel ? TalaanColors.blue : const Color(0xFFD1D5DB), width: sel ? 1.5 : 1),
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label ',
                  style: const TextStyle(color: TalaanColors.muted, fontWeight: FontWeight.w400),
                ),
                TextSpan(
                  text: '$n',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 14, fontFeatures: [FontFeature.tabularFigures()]),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          if (children.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 4, 14, 14),
              child: Text('Nothing here', style: TextStyle(fontSize: 13, color: TalaanColors.muted)),
            ),
          ...children,
        ],
      ),
    ),
  );
}

class _BorrowRow extends StatelessWidget {
  const _BorrowRow({required this.borrow, required this.person, required this.names, required this.late});

  final OpenBorrow borrow;
  final ProfileRow? person;
  final Map<String, String> names;
  final bool late;

  @override
  Widget build(BuildContext context) {
    final who = person?.fullName ?? person?.email ?? 'Unknown';
    final what = [
      for (final i in borrow.items)
        if (i.returnedAt == null) names[i.equipmentId] ?? 'Unknown item',
    ].join(', ');
    final at = borrow.borrow.handedOverAt;
    return Column(
      children: [
        const Divider(),
        InkWell(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => BorrowDetailScreen(borrowId: borrow.borrow.id))),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                PersonAvatar(name: who, avatarPath: person?.avatarPath),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(who, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      Text(
                        what,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: TalaanColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  // Same wording as the borrow detail: how long past the 24h limit.
                  late ? '${sinceLabel(at.add(overdueAfter), DateTime.now())} late' : clockTime(at),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: late ? FontWeight.w500 : FontWeight.w400,
                    color: late ? TalaanColors.late : TalaanColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EquipmentList extends StatelessWidget {
  const _EquipmentList({required this.title, required this.items});

  final String title;
  final List<EquipmentRow> items;

  @override
  Widget build(BuildContext context) => _Section(
    title: title,
    children: [
      for (final e in items) ...[
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              EquipmentPhoto(path: e.photoPath, width: 40, height: 40),
              const SizedBox(width: 12),
              Expanded(child: Text(e.name, style: const TextStyle(fontSize: 15))),
            ],
          ),
        ),
      ],
    ],
  );
}
