import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../borrow/availability.dart';
import '../data/local_db.dart';
import '../data/sync.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/format.dart';

/// The borrower's own borrows, newest first, with each item's state.
class MyBorrowsScreen extends ConsumerWidget {
  const MyBorrowsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final borrows = ref.watch(allBorrowsProvider).value ?? const <OpenBorrow>[];
    final names = {
      for (final e in ref.watch(equipmentProvider).value ?? const <EquipmentRow>[]) e.id: e.name,
    };
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(syncProvider).run(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'My borrows',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              if (borrows.isEmpty && ref.watch(firstSyncProvider).isLoading)
                const SkeletonList(rows: 3)
              else if (borrows.isEmpty)
                const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'Nothing borrowed yet',
                  hint: 'Pick gear on the Borrow tab to get a QR.',
                ),
              for (final b in borrows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  b.borrow.title,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                                ),
                              ),
                              Text(
                                shortDateTime(b.borrow.handedOverAt),
                                style: const TextStyle(fontSize: 13, color: TalaanColors.muted),
                              ),
                            ],
                          ),
                        ),
                        for (final i in b.items) ...[
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                Expanded(child: Text(names[i.equipmentId] ?? 'Unknown item')),
                                _ItemState(
                                  returnedAt: i.returnedAt,
                                  late: i.returnedAt == null && isOverdue(b.borrow.handedOverAt, now),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemState extends StatelessWidget {
  const _ItemState({required this.returnedAt, required this.late});

  final DateTime? returnedAt;
  final bool late;

  @override
  Widget build(BuildContext context) {
    if (returnedAt != null) {
      return Text(
        'Returned ${shortDate(returnedAt!)}',
        style: const TextStyle(fontSize: 13, color: TalaanColors.muted),
      );
    }
    return Text(
      late ? 'Late' : 'Out',
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: late ? TalaanColors.late : TalaanColors.text,
      ),
    );
  }
}
