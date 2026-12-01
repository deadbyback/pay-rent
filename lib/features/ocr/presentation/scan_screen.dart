import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pay_rent/app/theme/color_schemes.dart';
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/presentation/scan_frame_editing.dart';
import 'package:pay_rent/l10n/l10n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scan_screen.g.dart';

/// How the scan screen was left: a photo, or a wish to use another way.
sealed class ScanOutcome {
  const new();
}

/// A photo taken through the scan screen, with the frame the user aimed.
class ScanCapture extends ScanOutcome {
  const new({required this.photoPath, required this.originalPath, this.frame});

  /// The photo to keep with the reading, downsized.
  final String photoPath;

  /// The full-size picture, read by the recognizer.
  final String originalPath;
  final ViewFrame? frame;
}

/// The user would rather pick a photo from the gallery.
class ScanFromGallery extends ScanOutcome {
  const new();
}

/// The user would rather type the reading.
class ScanTypeInstead extends ScanOutcome {
  const new();
}

/// Opens the camera with a frame for the digits (FR-11). An interface so
/// tests need no camera.
abstract interface class MeterCamera {
  /// Opens the camera with the frame at [frame] (fractions of the view),
  /// or at the default place. [title] names the meter and [subtitle] says
  /// what it showed last time.
  Future<ScanOutcome?> capture(
    BuildContext context, {
    FrameRect? frame,
    String? title,
    String? subtitle,
  });
}

class ScanScreenCamera implements MeterCamera {
  const new();

  @override
  Future<ScanOutcome?> capture(
    BuildContext context, {
    FrameRect? frame,
    String? title,
    String? subtitle,
  }) => Navigator.of(context).push<ScanOutcome>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          ScanScreen(initialFrame: frame, title: title, subtitle: subtitle),
    ),
  );
}

@Riverpod(keepAlive: true)
MeterCamera meterCamera(Ref ref) => const ScanScreenCamera();

/// Live camera with a frame to aim at the meter's digits. The frame can be
/// dragged, resized from a corner and turned for a meter mounted on its
/// side; two fingers zoom the camera.
///
/// Laid out as in the design's Scan mockup: the meter on top, the camera
/// in the middle, the hint and the shutter between the gallery and typing
/// by hand at the bottom. Always dark, whatever the app theme.
class ScanScreen extends StatefulWidget {
  const new({this.initialFrame, this.title, this.subtitle, super.key});

  /// Where the frame starts, as fractions of the camera view.
  final FrameRect? initialFrame;

  /// The meter being read, and what it showed last time.
  final String? title;
  final String? subtitle;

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
    final theme = Theme.of(context);
    final controller = _controller;
    final title = widget.title;
    final subtitle = widget.subtitle;
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('scan.close'),
                    tooltip: l10n.cancel,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Symbols.close_rounded,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        if (title != null)
                          Text(
                            title,
                            key: const Key('scan.title'),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            key: const Key('scan.subtitle'),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: _muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('scan.torch'),
                    tooltip: l10n.scanTorch,
                    onPressed: controller == null ? null : _toggleTorch,
                    icon: Icon(
                      _torch
                          ? Symbols.flash_on_rounded
                          : Symbols.flash_off_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _feed(context, controller)),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Text(
                _failed ? l10n.scanCameraFailed : l10n.scanHint,
                key: const Key('scan.hint'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFDCE3E0),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _SideButton(
                    key: const Key('scan.gallery'),
                    icon: Symbols.photo_library_rounded,
                    tooltip: l10n.readingPhotoPick,
                    onPressed: _busy
                        ? null
                        : () =>
                              Navigator.of(context)
                                  .pop(const ScanFromGallery()),
                  ),
                  _Shutter(
                    busy: _busy,
                    label: l10n.scanShoot,
                    onTap: controller == null ? null : _shoot,
                  ),
                  _SideButton(
                    key: const Key('scan.type'),
                    icon: Symbols.keyboard_rounded,
                    tooltip: l10n.scanTypeInstead,
                    onPressed: _busy
                        ? null
                        : () =>
                              Navigator.of(context)
                                  .pop(const ScanTypeInstead()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The camera with the frame on top; the frame is in this view's pixels.
  Widget _feed(BuildContext context, CameraController? controller) =>
      LayoutBuilder(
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
                const ColoredBox(color: _feedBackground),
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
                PositionedDirectional(
                  end: 12,
                  bottom: 12,
                  child: _SideButton(
                    key: const Key('scan.rotate'),
                    icon: Symbols.rotate_90_degrees_cw_rounded,
                    tooltip: context.l10n.scanRotate,
                    onPressed: _rotate,
                    small: true,
                  ),
                ),
              ],
            ),
          );
        },
      );
}

/// The screen behind the camera, as in the mockup.
const _background = Color(0xFF0B0D0C);

/// Shown until the camera starts.
const _feedBackground = Color(0xFF2A2D2C);

/// Secondary text on the dark screen.
const _muted = Color(0xFFB8C2BE);

/// A round dark button next to the shutter.
class _SideButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.small = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final side = small ? 40.0 : 48.0;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        fixedSize: Size.square(side),
        minimumSize: Size.square(side),
        backgroundColor: small ? Colors.black54 : const Color(0xFF262A28),
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white38,
      ),
      icon: Icon(icon, size: small ? 20 : 24),
    );
  }
}

/// The white shutter with a ring around it.
class _Shutter extends StatelessWidget {
  const new({required this.busy, required this.label, required this.onTap});

  final bool busy;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      key: const Key('scan.shoot'),
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: busy ? Colors.white54 : Colors.white,
          ),
        ),
      ),
    ),
  );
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
      // The light theme's primary container, as in the mockup: it stays
      // light on the camera in both themes.
      ..color = AppColorSchemes.light.primaryContainer
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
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
          ..color = Colors.white24
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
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
