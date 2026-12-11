import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../borrow/qr_payload.dart';
import '../theme.dart';

/// Mockup 3: the request as a QR with a live countdown.
class QrScreen extends StatefulWidget {
  const QrScreen({super.key, required this.request, required this.itemNames});

  final BorrowRequest request;
  final List<String> itemNames;

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  late final Timer _tick;
  late final String _data = encodeRequest(widget.request);

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = qrLifetime - DateTime.now().toUtc().difference(widget.request.createdAt);
    final expired = left <= Duration.zero;
    final mmss = '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    const muted = TextStyle(fontSize: 14, color: TalaanColors.muted);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Borrow request', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                children: [
                  Text(
                    expired ? 'This code has expired' : 'Show this code to the admin',
                    style: muted.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 20),
                  SizedBox.square(
                    dimension: 231,
                    child: expired
                        ? const Icon(Icons.qr_code_2, size: 120, color: TalaanColors.border)
                        : Semantics(
                            label: 'Borrow request QR code',
                            child: QrImageView(data: _data, padding: EdgeInsets.zero),
                          ),
                  ),
                  const SizedBox(height: 20),
                  if (expired)
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Expired, make a new one'),
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.schedule, size: 16, color: TalaanColors.muted),
                        const SizedBox(width: 6),
                        const Text('Expires in ', style: muted),
                        Text(
                          mmss,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _row('Event', widget.request.title),
                const Divider(),
                _row('Items', '${widget.itemNames.length}'),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final name in widget.itemNames)
                        Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(name)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: TalaanColors.muted)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
