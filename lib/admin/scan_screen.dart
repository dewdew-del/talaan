import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../theme.dart';
import 'confirm_screen.dart';
import 'handover_controller.dart';

/// Camera view that reads a borrower's QR and opens Confirm.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (_busy || raw == null) return;
    _busy = true;
    final ScanResult result;
    try {
      result = await ref.read(handoverControllerProvider).scan(raw);
    } catch (e) {
      // Don't leave the scanner dead after an unexpected error.
      debugPrint('Scan failed: $e');
      if (mounted) setState(() => _message = 'Could not read that. Try again.');
      _busy = false;
      return;
    }
    if (!mounted) return;
    switch (result) {
      case ScanExpired():
        setState(() => _message = 'QR expired. Ask the borrower to make a new one.');
      case ScanInvalid(:final reason):
        setState(() => _message = reason);
      case final ScanOk ok:
        setState(() => _message = null);
        await _camera.stop();
        if (!mounted) return;
        final saved = await Navigator.of(
          context,
        ).push<bool>(MaterialPageRoute(builder: (_) => ConfirmScreen(scan: ok)));
        if (!mounted) return;
        if (saved == true) return Navigator.of(context).pop(true);
        await _camera.start();
    }
    _busy = false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: const Text('Scan QR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
    ),
    body: Stack(
      children: [
        MobileScanner(controller: _camera, onDetect: _onDetect),
        IgnorePointer(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Point at the borrower's QR",
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
        if (_message != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 32,
            child: Material(
              color: TalaanColors.card,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  _message!,
                  style: const TextStyle(color: TalaanColors.late, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
      ],
    ),
  );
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
