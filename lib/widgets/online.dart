import 'package:flutter/material.dart';

/// Runs an online-only admin action (Equipment, People). Returns false and says
/// "Needs internet" if it fails; these edits are not queued offline (plan Task 10).
Future<bool> runOnline(BuildContext context, Future<void> Function() action) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } catch (e) {
    debugPrint('Online action failed: $e');
    messenger.showSnackBar(const SnackBar(content: Text('Needs internet. Try again when online.')));
    return false;
  }
}
