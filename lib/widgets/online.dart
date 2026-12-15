import 'package:flutter/material.dart';
import 'ui.dart';

/// Runs an online-only admin action (Equipment, People). Returns false and says
/// "Needs internet" if it fails; these edits are not queued offline (plan Task 10).
Future<bool> runOnline(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    debugPrint('Online action failed: $e');
    if (context.mounted) toast(context, 'Needs internet. Try again when online.', error: true);
    return false;
  }
}
