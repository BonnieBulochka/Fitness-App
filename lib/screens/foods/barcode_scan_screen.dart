import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../services/barcodes.dart';

/// Pops with the product number of the first code detected: ordinary
/// barcodes and the square Data Matrix codes on Russian products. A code
/// that can't be scanned (worn, curved) can be typed in.
class BarcodeScanScreen extends StatefulWidget {
  const BarcodeScanScreen({super.key});

  @override
  State<BarcodeScanScreen> createState() => _BarcodeScanScreenState();
}

class _BarcodeScanScreenState extends State<BarcodeScanScreen> {
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.itf14,
      BarcodeFormat.dataMatrix,
      BarcodeFormat.qrCode,
    ],
  );
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _found(String code) {
    if (_done) return;
    _done = true;
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(code);
  }

  Future<void> _type() async {
    final code = await showDialog<String>(context: context, builder: (_) => const BarcodeInputDialog());
    if (code != null && mounted) _found(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan barcode'),
        actions: [
          IconButton(
            tooltip: 'Light',
            icon: const Icon(Icons.flashlight_on_outlined),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              // A web address or a promotion code is not a product: go on.
              final code = capture.barcodes
                  .map((b) => b.rawValue)
                  .whereType<String>()
                  .map(productNumber)
                  .whereType<String>()
                  .firstOrNull;
              if (code != null) _found(code);
            },
          ),
          Center(
            child: Container(
              width: 260,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 32,
            child: FilledButton.tonalIcon(
              key: const Key('typeBarcode'),
              icon: const Icon(Icons.keyboard_outlined),
              label: const Text('Type the number instead'),
              onPressed: _type,
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for the digits under the barcode; pops with the product number.
class BarcodeInputDialog extends StatefulWidget {
  const BarcodeInputDialog({super.key});

  @override
  State<BarcodeInputDialog> createState() => _BarcodeInputDialogState();
}

class _BarcodeInputDialogState extends State<BarcodeInputDialog> {
  final _c = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _ok() {
    final code = productNumber(_c.text);
    if (code == null) {
      setState(() => _error = 'Check the digits – this number is not complete');
    } else {
      Navigator.pop(context, code);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Barcode number'),
    content: TextField(
      key: const Key('barcodeInput'),
      controller: _c,
      autofocus: true,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(hintText: 'The digits under the bars', errorText: _error),
      onSubmitted: (_) => _ok(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _ok, child: const Text('Search')),
    ],
  );
}
