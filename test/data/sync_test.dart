import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:talaan/data/sync.dart';

void main() {
  test('a sync asked for mid-run gets its own full run afterwards, never overlapping', () async {
    var running = 0, maxRunning = 0, runs = 0;
    final gates = [Completer<void>(), Completer<void>()];
    final run = serial(() async {
      running++;
      maxRunning = running > maxRunning ? running : maxRunning;
      await gates[runs++].future;
      running--;
    });

    final first = run();
    final second = run(); // e.g. a second return tapped while the first still uploads
    await Future<void>.delayed(Duration.zero);
    expect(runs, 1, reason: 'the second waits for the first');
    gates[0].complete();
    await first;
    await Future<void>.delayed(Duration.zero);
    expect(runs, 2, reason: 'then runs on its own, so it sends what was queued meanwhile');
    gates[1].complete();
    await second;
    expect(maxRunning, 1);
  });

  test('a failed run does not stop later runs', () async {
    var runs = 0;
    final run = serial(() async {
      runs++;
      if (runs == 1) throw StateError('offline');
    });
    await expectLater(run(), throwsStateError);
    await run();
    expect(runs, 2);
  });
}
