import 'package:flutter/material.dart';

import '../profile/profile_screen.dart';
import 'equipment_grid_screen.dart';
import 'my_borrows_screen.dart';

/// Borrower tabs: Borrow, My borrows, Profile (spec §10).
class BorrowerHome extends StatefulWidget {
  const BorrowerHome({super.key});

  @override
  State<BorrowerHome> createState() => _BorrowerHomeState();
}

class _BorrowerHomeState extends State<BorrowerHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _tab,
      children: const [EquipmentGridScreen(), MyBorrowsScreen(), ProfileScreen()],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.add), label: 'Borrow'),
        NavigationDestination(icon: Icon(Icons.format_list_bulleted), label: 'My borrows'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
      ],
    ),
  );
}
