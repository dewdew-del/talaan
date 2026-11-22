import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_repository.dart';
import '../logo.dart';
import '../profile/profile_screen.dart';
import '../widgets/photos.dart';
import 'history_screen.dart';
import 'on_loan_screen.dart';

/// Admin tabs: On loan, History, Equipment, People (spec §10).
class AdminHome extends ConsumerStatefulWidget {
  const AdminHome({super.key});

  @override
  ConsumerState<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends ConsumerState<AdminHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    ref.watch(gateProvider); // the avatar follows profile changes
    final me = ref.read(authRepositoryProvider).profile!;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            TalaanLogo(size: 24),
            SizedBox(width: 8),
            Text('Talaan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
            icon: PersonAvatar(name: me.fullName ?? me.email, avatarPath: me.avatarPath, size: 32),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: const [OnLoanScreen(), HistoryScreen(), _Soon('Equipment'), _Soon('People')],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'On loan'),
          NavigationDestination(icon: Icon(Icons.schedule), label: 'History'),
          NavigationDestination(icon: Icon(Icons.photo_camera_outlined), label: 'Equipment'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'People'),
        ],
      ),
    );
  }
}

// shortcut: tab placeholders until Task 10 builds Equipment and People.
class _Soon extends StatelessWidget {
  const _Soon(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Center(child: Text(label));
}
