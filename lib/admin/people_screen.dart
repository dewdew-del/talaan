import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_repository.dart';
import '../data/local_db.dart';
import '../data/sync.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/online.dart';
import '../widgets/photos.dart';

final pendingCountProvider = Provider<int>(
  (ref) =>
      (ref.watch(profilesProvider).value ?? const <ProfileRow>[]).where((p) => p.status == 'pending').length,
);

/// The People tab icon, badged with how many sign-ins wait for approval.
class PeopleNavIcon extends ConsumerWidget {
  const PeopleNavIcon({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(pendingCountProvider);
    return Badge(
      isLabelVisible: n > 0,
      backgroundColor: TalaanColors.blue,
      label: Text('$n'),
      child: const Icon(Icons.people_outline),
    );
  }
}

/// Approve pending BISU sign-ins, change roles, deactivate. Online only.
class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(profilesProvider).value ?? const <ProfileRow>[];
    if (all.isEmpty && ref.watch(firstSyncProvider).isLoading) {
      return const Padding(padding: EdgeInsets.fromLTRB(16, 72, 16, 16), child: SkeletonList());
    }
    final meId = ref.read(authRepositoryProvider).profile?.id;
    List<ProfileRow> by(String status) => all.where((p) => p.status == status).toList();

    Future<void> update(ProfileRow p, Map<String, dynamic> changes) async {
      final ok = await runOnline(
        context,
        () => Supabase.instance.client.from('profiles').update(changes).eq('id', p.id),
      );
      if (ok) await ref.read(syncProvider).run();
    }

    Widget section(String title, List<ProfileRow> people) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
            for (final p in people) ...[
              const Divider(),
              _PersonRow(
                person: p,
                isMe: p.id == meId,
                onApprove: () => update(p, {
                  'status': 'approved',
                  'approved_by': meId,
                  'approved_at': DateTime.now().toUtc().toIso8601String(),
                }),
                onDeactivate: () => update(p, {'status': 'deactivated'}),
                onReactivate: () => update(p, {'status': 'approved'}),
                onRole: (role) => update(p, {'role': role}),
              ),
            ],
          ],
        ),
      ),
    );

    final pending = by('pending'), approved = by('approved'), off = by('deactivated');
    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider).run(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'People',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          if (pending.isNotEmpty) section('Waiting for approval', pending),
          section('Approved', approved),
          if (off.isNotEmpty) section('Deactivated', off),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.isMe,
    required this.onApprove,
    required this.onDeactivate,
    required this.onReactivate,
    required this.onRole,
  });

  final ProfileRow person;
  final bool isMe;
  final VoidCallback onApprove, onDeactivate, onReactivate;
  final void Function(String role) onRole;

  @override
  Widget build(BuildContext context) {
    final name = person.fullName ?? person.email;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          PersonAvatar(name: name, avatarPath: person.avatarPath),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                Text(
                  person.role == 'admin' ? '${person.email} · Admin' : person.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: TalaanColors.muted),
                ),
              ],
            ),
          ),
          if (person.status == 'pending')
            FilledButton(
              onPressed: onApprove,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 36)),
              child: const Text('Approve'),
            )
          else if (!isMe) // an admin can't lock themselves out
            PopupMenuButton<String>(
              tooltip: 'Actions',
              onSelected: (v) => switch (v) {
                'admin' || 'borrower' => onRole(v),
                'deactivate' => onDeactivate(),
                _ => onReactivate(),
              },
              itemBuilder: (_) => [
                if (person.status == 'approved') ...[
                  PopupMenuItem(
                    value: person.role == 'admin' ? 'borrower' : 'admin',
                    child: Text(person.role == 'admin' ? 'Make borrower' : 'Make admin'),
                  ),
                  const PopupMenuItem(value: 'deactivate', child: Text('Deactivate')),
                ] else
                  const PopupMenuItem(value: 'reactivate', child: Text('Reactivate')),
              ],
            ),
        ],
      ),
    );
  }
}
