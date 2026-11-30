import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/presentation/scan_frame_editing.dart';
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
  /// Opens the camera with the frame at [frame] (fractions of the view),
  /// or at the default place.
  Future<ScanCapture?> capture(BuildContext context, {FrameRect? frame});
}

class ScanScreenCamera implements MeterCamera {
  const new();

  @override
  Future<ScanCapture?> capture(BuildContext context, {FrameRect? frame}) =>
      Navigator.of(context).push<ScanCapture>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => ScanScreen(initialFrame: frame),
        ),
      );
}

@Riverpod(keepAlive: true)
MeterCamera meterCamera(Ref ref) => const ScanScreenCamera();

/// Live camera with a frame to aim at the meter's digits. The frame can be
/// dragged, resized from a corner and turned for a meter mounted on its
/// side; two fingers zoom the camera.
class ScanScreen extends StatefulWidget {
  const new({this.initialFrame, super.key});

  /// Where the frame starts, as fractions of the view.
  final FrameRect? initialFrame;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

enum _Drag { none, move, resize, zoom }

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  var _torch = false;
  var _busy = false;
  var _failed = false;

  /// The frame in view pixels; set on the first layout.
  Rect? _frame;
  Size? _view;

  _Drag _drag = .none;

  /// The corner that stays put while another one is dragged.
  late Offset _anchor;
  var _minZoom = 1.0;
  var _maxZoom = 1.0;
  var _zoom = 1.0;
  var _zoomAtStart = 1.0;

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
      final minZoom = await controller.getMinZoomLevel();
      final maxZoom = await controller.getMaxZoomLevel();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _torch = false;
        _minZoom = minZoom;
        _maxZoom = maxZoom;
        _zoom = minZoom;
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

  void _rotate() {
    final frame = _frame;
    final view = _view;
    if (frame == null || view == null) return;
    setState(() => _frame = rotateFrame(frame, view));
  }

  void _onScaleStart(ScaleStartDetails details) {
    final frame = _frame;
    if (frame == null) return;
    if (details.pointerCount >= 2) {
      _drag = _Drag.zoom;
      _zoomAtStart = _zoom;
      return;
    }
    final point = details.localFocalPoint;
    if (anchorFor(frame, point) case final anchor?) {
      _drag = _Drag.resize;
      _anchor = anchor;
    } else if (frame.inflate(8).contains(point)) {
      _drag = _Drag.move;
    } else {
      _drag = _Drag.none;
    }
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final frame = _frame;
    final view = _view;
    if (frame == null || view == null) return;
    if (details.pointerCount >= 2 && _drag != _Drag.zoom) {
      _drag = _Drag.zoom;
      _zoomAtStart = _zoom;
    }
    switch (_drag) {
      case _Drag.zoom:
        final zoom = (_zoomAtStart * details.scale).clamp(_minZoom, _maxZoom);
        if (zoom != _zoom) {
          _zoom = zoom;
          unawaited(_controller?.setZoomLevel(zoom).catchError((Object _) {}));
        }
      case _Drag.move:
        setState(
          () => _frame = moveFrame(frame, details.focalPointDelta, view),
        );
      case _Drag.resize:
        setState(
          () => _frame = resizeFrame(_anchor, details.localFocalPoint, view),
        );
      case _Drag.none:
        break;
    }
  }

  Future<void> _shoot() async {
    final controller = _controller;
    final frame = _frame;
    final view = _view;
    if (controller == null || frame == null || view == null || _busy) return;
    setState(() => _busy = true);
    try {
      final picture = await controller.takePicture();
      if (_torch) await controller.setFlashMode(FlashMode.off);
      final stored = await shrinkPhoto(
        picture.path,
        p.join(p.dirname(picture.path), 'meter-${p.basename(picture.path)}'),
      );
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
          if (_view != view) {
            final old = _view;
            _frame = switch ((_frame, old)) {
              (final frame?, final old?) => frameFromFraction(
                frameToFraction(frame, old),
                view,
              ),
              _ =>
                widget.initialFrame == null
                    ? scanFrame(view)
                    : frameFromFraction(widget.initialFrame!, view),
            };
            _view = view;
          }
          final frame = _frame!;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: _onScaleStart,
            onScaleUpdate: _onScaleUpdate,
            onScaleEnd: (_) => _drag = _Drag.none,
            child: Stack(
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
                CustomPaint(
                  key: const Key('scan.frame'),
                  painter: _FramePainter(frame),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(56, 12, 56, 0),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Text(
                        _failed ? l10n.scanCameraFailed : l10n.scanHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(color: Colors.white),
                      ),
                    ),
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
                            onTap: controller == null ? null : _shoot,
                            child: Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 4,
                                ),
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
                          IconButton(
                            key: const Key('scan.rotate'),
                            tooltip: l10n.scanRotate,
                            onPressed: _rotate,
                            icon: const Icon(
                              Symbols.rotate_90_degrees_cw_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Dims everything outside the frame and marks its corners, which resize
/// it.
class _FramePainter extends CustomPainter {
  const new(this.frame);

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(frame, const Radius.circular(16));
    final corner = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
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
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    const arm = 22.0;
    for (final (point, dx, dy) in [
      (frame.topLeft, 1.0, 1.0),
      (frame.topRight, -1.0, 1.0),
      (frame.bottomLeft, 1.0, -1.0),
      (frame.bottomRight, -1.0, -1.0),
    ]) {
      canvas
        ..drawLine(point, point + Offset(arm * dx, 0), corner)
        ..drawLine(point, point + Offset(0, arm * dy), corner);
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.frame != frame;
}
