import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/label_parser.dart';
import '../../services/label_scanner.dart';

/// Live nutrition label reader: point the camera at the table and the values
/// fill in by themselves. When calories, protein, carbs and fat are found and
/// add up, it finishes automatically; the user then checks and corrects them
/// in the product form. Pops with a [ParsedLabel].
class LabelScanScreen extends StatefulWidget {
  const LabelScanScreen({super.key});

  @override
  State<LabelScanScreen> createState() => _LabelScanScreenState();
}

class _LabelScanScreenState extends State<LabelScanScreen> with WidgetsBindingObserver {
  final _scanner = LabelScanner();
  CameraController? _camera;
  String? _error;
  bool _processing = false;
  bool _done = false;
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);
  ParsedLabel? _best;
  final _votes = LabelVotes();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  Future<void> _start() async {
    try {
      final cams = await availableCameras();
      final back = cams.where((c) => c.lensDirection == CameraLensDirection.back).firstOrNull ?? cams.firstOrNull;
      if (back == null) {
        setState(() => _error = 'No camera on this device. Choose a photo of the label instead.');
        return;
      }
      final c = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: defaultTargetPlatform == TargetPlatform.iOS
            ? ImageFormatGroup.bgra8888
            : ImageFormatGroup.nv21,
      );
      await c.initialize();
      await c.setFocusMode(FocusMode.auto);
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _camera = c);
      await c.startImageStream((img) => _onFrame(img, back.sensorOrientation));
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.code.contains('Denied')
            ? 'Camera access is off. Allow it in Settings, or choose a photo of the label.'
            : 'The camera could not start. Choose a photo of the label instead.',
      );
    }
  }

  Future<void> _onFrame(CameraImage img, int rotation) async {
    final now = DateTime.now();
    if (_processing || _done || now.difference(_last).inMilliseconds < 600) return;
    _processing = true;
    _last = now;
    try {
      final reading = await _scanner.scanFrame(img, rotation: rotation);
      if (!mounted || _done) return;
      if (reading.isEmpty) return;
      _votes.add(reading);
      final best = _votes.best;
      // Done when the values add up and were read the same twice, or when
      // they were read the same three times (labels that don't add up
      // exactly, e.g. with alcohol or polyols).
      final confirmed = (best.plausible && _votes.agreed(2)) || (best.complete && _votes.agreed(3));
      setState(() => _best = best);
      if (confirmed) _finish();
    } catch (_) {
      // A bad frame is skipped; the next one is tried.
    } finally {
      _processing = false;
    }
  }

  Future<void> _finish() async {
    if (_done) return;
    _done = true;
    HapticFeedback.mediumImpact();
    await _camera?.stopImageStream().catchError((_) {});
    if (mounted) Navigator.of(context).pop(_best);
  }

  Future<void> _fromPhoto(ImageSource source) async {
    final photo = await ImagePicker().pickImage(source: source, maxWidth: 2400);
    if (photo == null || !mounted) return;
    setState(() => _processing = true);
    try {
      final parsed = await _scanner.scanImage(photo.path);
      if (!mounted) return;
      _done = true;
      Navigator.of(context).pop(parsed.merge(_best));
    } catch (_) {
      if (mounted) {
        setState(() => _processing = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not read that photo.')));
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _camera;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _camera = null;
      c.dispose();
    } else if (state == AppLifecycleState.resumed && !_done) {
      _start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera?.dispose();
    _scanner.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = _camera;
    final b = _best;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan nutrition label'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (c != null && c.value.isInitialized)
                  ClipRect(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: c.value.previewSize?.height ?? 720,
                        height: c.value.previewSize?.width ?? 1280,
                        child: CameraPreview(c),
                      ),
                    ),
                  )
                else
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: _error == null
                          ? const CircularProgressIndicator()
                          : Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                    ),
                  ),
                if (c != null)
                  Center(
                    child: FractionallySizedBox(
                      widthFactor: 0.86,
                      heightFactor: 0.6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                if (c != null)
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 12,
                    child: Text(
                      'Fill the frame with the nutrition table and hold still',
                      textAlign: TextAlign.center,
                      style: t.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        shadows: const [Shadow(blurRadius: 6)],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Material(
            color: t.colorScheme.surface,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _Value('kcal', b?.kcal, ''),
                        _Value('Protein', b?.protein, ' g'),
                        _Value('Carbs', b?.carbs, ' g'),
                        _Value('Fat', b?.fat, ' g'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      b == null || b.found == 0
                          ? 'Looking for the label…'
                          : b.complete
                          ? 'Checking the numbers…'
                          : 'Found ${b.found} of 4 – keep the camera steady',
                      textAlign: TextAlign.center,
                      style: t.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Photo'),
                            onPressed: _processing && c == null ? null : () => _fromPhoto(ImageSource.gallery),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            key: const Key('useLabelValues'),
                            onPressed: b == null || b.found == 0 ? null : _finish,
                            child: const Text('Use these values'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.label, this.value, this.unit);
  final String label;
  final double? value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final v = value;
    return Expanded(
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              v == null ? '–' : '${v == v.roundToDouble() ? v.round() : v.toStringAsFixed(1)}$unit',
              key: ValueKey(v),
              style: t.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: v == null ? t.colorScheme.onSurfaceVariant : t.colorScheme.primary,
              ),
            ),
          ),
          Text(label, style: t.textTheme.labelSmall),
        ],
      ),
    );
  }
}
