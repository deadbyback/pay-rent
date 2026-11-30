import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/l10n/l10n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scan_screen.g.dart';

/// A photo taken through the scan screen, with the frame the user aimed.
class ScanCapture {
  const new({required this.photoPath, required this.originalPath, this.frame});

  /// The photo to keep with the reading, downsized.
  final String photoPath;

  /// The full-size picture, read by the recognizer.
  final String originalPath;
  final ViewFrame? frame;
}

/// Opens the camera with a frame for the digits (FR-11). An interface so
/// tests need no camera.
abstract interface class MeterCamera {
  Future<ScanCapture?> capture(BuildContext context);
}

class ScanScreenCamera implements MeterCamera {
  const new();

  @override
  Future<ScanCapture?> capture(BuildContext context) => Navigator.of(context)
      .push<ScanCapture>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const ScanScreen(),
        ),
      );
}

@Riverpod(keepAlive: true)
MeterCamera meterCamera(Ref ref) => const ScanScreenCamera();

/// The frame: a wide box a little above the middle, as drums are.
Rect scanFrame(Size view) {
  final width = view.width * 0.86;
  final height = width / 3;
  return Rect.fromLTWH(
    (view.width - width) / 2,
    view.height * 0.4 - height / 2,
    width,
    height,
  );
}

/// Live camera with a frame to aim at the meter's digits.
class ScanScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  var _torch = false;
  var _busy = false;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller = null;
      unawaited(controller.dispose());
      setState(() {});
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_start());
    }
  }

  Future<void> _start() async {
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.veryHigh,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _torch = false;
      });
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _toggleTorch() async {
    final controller = _controller;
    if (controller == null) return;
    final on = !_torch;
    try {
      await controller.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      setState(() => _torch = on);
    } on CameraException {
      // No torch on this camera.
    }
  }

  Future<void> _shoot(Size view) async {
    final controller = _controller;
    if (controller == null || _busy) return;
    setState(() => _busy = true);
    try {
      final picture = await controller.takePicture();
      if (_torch) await controller.setFlashMode(FlashMode.off);
      final stored = await shrinkPhoto(
        picture.path,
        p.join(p.dirname(picture.path), 'meter-${p.basename(picture.path)}'),
      );
      final frame = scanFrame(view);
      if (!mounted) return;
      Navigator.of(context).pop(
        ScanCapture(
          photoPath: stored,
          originalPath: picture.path,
          frame: ViewFrame(
            viewWidth: view.width,
            viewHeight: view.height,
            left: frame.left,
            top: frame.top,
            width: frame.width,
            height: frame.height,
          ),
        ),
      );
    } on CameraException {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final view = constraints.biggest;
          final frame = scanFrame(view);
          return Stack(
            fit: StackFit.expand,
            children: [
              if (controller != null && controller.value.isInitialized)
                FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: 1000 / controller.value.aspectRatio,
                    height: 1000,
                    child: CameraPreview(controller),
                  ),
                ),
              CustomPaint(painter: _FramePainter(frame)),
              Positioned(
                left: 24,
                right: 24,
                bottom: view.height - frame.top + 16,
                child: Text(
                  _failed ? l10n.scanCameraFailed : l10n.scanHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: Colors.white),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    key: const Key('scan.close'),
                    tooltip: l10n.cancel,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Symbols.close_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          key: const Key('scan.torch'),
                          tooltip: l10n.scanTorch,
                          onPressed: controller == null ? null : _toggleTorch,
                          icon: Icon(
                            _torch
                                ? Symbols.flashlight_on_rounded
                                : Symbols.flashlight_off_rounded,
                            color: Colors.white,
                          ),
                        ),
                        GestureDetector(
                          key: const Key('scan.shoot'),
                          onTap: controller == null ? null : () => _shoot(view),
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                            ),
                            padding: const EdgeInsets.all(4),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _busy ? Colors.white54 : Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Dims everything outside the frame.
class _FramePainter extends CustomPainter {
  const new(this.frame);

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(frame, const Radius.circular(16));
    canvas
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(Offset.zero & size),
          Path()..addRRect(box),
        ),
        Paint()..color = Colors.black54,
      )
      ..drawRRect(
        box,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.frame != frame;
}
