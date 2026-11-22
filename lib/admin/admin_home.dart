import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_repository.dart';
import '../logo.dart';
import '../profile/profile_screen.dart';
import '../widgets/photos.dart';
import 'scan_screen.dart';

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
        children: const [_ScanOnly(), _Soon('History'), _Soon('Equipment'), _Soon('People')],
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

/// Opens the scanner; used by the On loan tab.
class ScanButton extends StatelessWidget {
  const ScanButton({super.key});

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ScanScreen())),
    icon: const Icon(Icons.qr_code_scanner, size: 18),
    label: const Text('Scan QR'),
  );
}

// shortcut: tab placeholders until Tasks 9-10 build On loan, History, Equipment and People.
class _ScanOnly extends StatelessWidget {
  const _ScanOnly();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Column(children: [ScanButton()]),
  );
}

class _Soon extends StatelessWidget {
  const _Soon(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Center(child: Text(label));
}
