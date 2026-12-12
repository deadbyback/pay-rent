import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pay_rent/app/theme/app_design.dart';
import 'package:pay_rent/app/theme/app_text_styles.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/color_schemes.dart';
import 'package:pay_rent/app/theme/drum_colors.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/core/widgets/night/night_state_screen.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart';
import 'package:pay_rent/features/ocr/data/preview_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/live_readings.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:pay_rent/features/ocr/presentation/scan_frame_editing.dart';
import 'package:pay_rent/features/readings/data/photo_picker.dart';
import 'package:pay_rent/l10n/l10n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scan_screen.g.dart';

/// How the scan screen was left: a photo, or a wish to use another way.
sealed class ScanOutcome {
  const new();
}

/// A photo taken (or picked from the gallery) through the scan screen,
/// with the frame the user aimed.
class ScanCapture extends ScanOutcome {
  const new({
    required this.photoPath,
    required this.originalPath,
    this.frame,
    this.candidates = const [],
    this.fromGallery = false,
  });

  /// The photo to keep with the reading, downsized.
  final String photoPath;

  /// The full-size picture, read by the recognizer.
  final String originalPath;
  final ViewFrame? frame;

  /// What the screen had read by the time the photo was taken: from the
  /// live camera, or from the gallery photo itself. Empty when nothing
  /// sure enough was read.
  final List<ReadingCandidate> candidates;

  /// The photo came from the gallery. Its [frame] is then on the photo
  /// itself (see [frameOnPhoto]) and is not this meter's camera frame;
  /// [candidates] were read from this very photo and frame.
  final bool fromGallery;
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
  /// what it showed last time. With [expectation], the digits inside the
  /// frame are read live, before the shot.
  Future<ScanOutcome?> capture(
    BuildContext context, {
    FrameRect? frame,
    String? title,
    String? subtitle,
    ReadingExpectation? expectation,
  });
}

class ScanScreenCamera implements MeterCamera {
  const new({required this.recognizer, required this.picker});

  final MeterTextRecognizer recognizer;
  final PhotoPicker picker;

  @override
  Future<ScanOutcome?> capture(
    BuildContext context, {
    FrameRect? frame,
    String? title,
    String? subtitle,
    ReadingExpectation? expectation,
  }) => Navigator.of(context).push<ScanOutcome>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => ScanScreen(
        initialFrame: frame,
        title: title,
        subtitle: subtitle,
        expectation: expectation,
        recognizer: recognizer,
        picker: picker,
      ),
    ),
  );
}

@Riverpod(keepAlive: true)
MeterCamera meterCamera(Ref ref) => ScanScreenCamera(
  recognizer: ref.watch(meterTextRecognizerProvider),
  picker: ref.watch(photoPickerProvider),
);

/// Live camera with a frame to aim at the meter's digits. The frame can be
/// dragged, resized from a corner and turned for a meter mounted on its
/// side; two fingers zoom the camera.
///
/// With an [expectation], what's inside the frame is read a few times a
/// second and shown next to it, so the user sees whether the digits read
/// before taking the photo. A photo from the gallery opens in place of
/// the camera, under the same frame, and is read whenever the frame or
/// the photo stops moving; one finger outside the frame pans the photo
/// and two fingers zoom it.
///
/// Laid out as in the design's Scan mockup: the meter on top, the camera
/// in the middle, the hint and the shutter between the gallery and typing
/// by hand at the bottom. Always dark, whatever the app theme.
class ScanScreen extends StatefulWidget {
  const new({
    required this.recognizer,
    required this.picker,
    this.initialFrame,
    this.title,
    this.subtitle,
    this.expectation,
    super.key,
  });

  final MeterTextRecognizer recognizer;
  final PhotoPicker picker;

  /// What the meter's reading looks like; `null` reads nothing live.
  final ReadingExpectation? expectation;

  /// Where the frame starts, as fractions of the camera view.
  final FrameRect? initialFrame;

  /// The meter being read, and what it showed last time.
  final String? title;
  final String? subtitle;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

enum _Drag { none, move, resize, zoom, pan }

/// How often the live camera looks at the digits.
const liveInterval = Duration(milliseconds: 350);

/// How long the frame or the photo rests before a gallery photo is read.
const photoReadDelay = Duration(milliseconds: 400);

/// A gallery photo opened in place of the camera.
class _Photo {
  new(this.path);

  final String path;

  /// Its size once loaded.
  Size? size;
  double scale = 1;
  Offset offset = .zero;
}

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

  /// The photo's scale and offset, and the point under the fingers, when
  /// two fingers went down on it.
  var _photoScaleAtStart = 1.0;
  Offset _photoOffsetAtStart = .zero;
  Offset _focalAtStart = .zero;

  /// What the live camera has read lately.
  LiveReadings? _live;
  var _liveBusy = false;
  var _streaming = false;
  DateTime _lastLook = DateTime.fromMillisecondsSinceEpoch(0);

  /// The camera's rotation from the sensor to the screen.
  var _sensorRotation = 90;

  /// A gallery photo shown instead of the camera, and what it reads.
  _Photo? _photo;
  var _photoCandidates = const <ReadingCandidate>[];
  var _photoReading = false;

  /// The recognizer itself failed (not "found nothing"): the screen says
  /// so, instead of looking for digits forever.
  var _photoFailed = false;
  var _liveFailures = 0;
  var _picking = false;
  Timer? _photoTimer;

  /// Bumped whenever what's read goes stale: the frame moved, the source
  /// changed. A recognition that started before is thrown away.
  var _generation = 0;

  /// What the screen shows as read, and how sure it is.
  List<ReadingCandidate> get _candidates =>
      _photo != null ? _photoCandidates : (_live?.candidates ?? const []);

  LiveState get _liveState => _photo != null
      ? (_photoReading && _photoCandidates.isEmpty
            ? LiveState.searching
            : liveStateOf(_photoCandidates))
      : (_live?.state ?? LiveState.searching);

  /// The screen is reading right now and hasn't settled on a value: the
  /// readout and the frame show it, so a wait doesn't look like a freeze.
  bool get _scanning {
    if (widget.expectation == null) return false;
    final reading = _photo != null
        ? _photoReading
        : _streaming && _controller != null && !_busy;
    final settled =
        _liveState == LiveState.sure || _liveState == LiveState.partial;
    final failed = _photo != null ? _photoFailed : _liveFailures >= 3;
    return reading && !settled && !failed;
  }

  @override
  void initState() {
    super.initState();
    if (widget.expectation case final expectation?) {
      _live = LiveReadings(expectation);
    }
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _photoTimer?.cancel();
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller = null;
      _streaming = false;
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
        _sensorRotation = back.sensorOrientation;
      });
      await _startLive();
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Starts reading preview frames, unless there's nothing to read for or
  /// a gallery photo is shown.
  Future<void> _startLive() async {
    final controller = _controller;
    if (_live == null || controller == null || _streaming || _photo != null) {
      return;
    }
    try {
      await controller.startImageStream(_onPreview);
      _streaming = true;
      if (mounted) setState(() {});
    } on Object {
      // No live reading on this camera: the shot is still read.
    }
  }

  Future<void> _stopLive() async {
    final controller = _controller;
    if (!_streaming || controller == null) return;
    _streaming = false;
    try {
      await controller.stopImageStream();
    } on Object {
      // Already stopped.
    }
  }

  /// Takes a preview frame now and then, one at a time.
  void _onPreview(CameraImage image) {
    final now = DateTime.now();
    if (_liveBusy ||
        _busy ||
        _photo != null ||
        now.difference(_lastLook) < liveInterval) {
      return;
    }
    final frame = _frame;
    final view = _view;
    if (frame == null || view == null || _drag != _Drag.none) return;
    _liveBusy = true;
    _lastLook = now;
    unawaited(
      _look(
        PreviewFrame(
          width: image.width,
          height: image.height,
          rotation: _sensorRotation,
          planes: [
            for (final plane in image.planes)
              PreviewPlane(
                plane.bytes,
                rowStride: plane.bytesPerRow,
                pixelStride: plane.bytesPerPixel ?? 1,
              ),
          ],
        ),
        _viewFrame(frame, view),
      ),
    );
  }

  /// Every other look reads the frame upside down: a tall frame can't tell
  /// which way the digits run. While nothing has been found, every third
  /// pair of looks reads the frame turned a quarter instead, for a meter
  /// on its side under the default wide frame.
  var _looks = 0;

  Future<void> _look(PreviewFrame preview, ViewFrame frame) async {
    final generation = _generation;
    try {
      final look = _looks++;
      final turned = (_live?.candidates.isEmpty ?? true) && look ~/ 2 % 3 == 2;
      final results = await widget.recognizer.readPreview(
        preview,
        turned ? frame.turned : frame,
        turn: look.isEven ? 0 : 180,
      );
      final live = _live;
      if (!mounted || live == null || generation != _generation) return;
      _liveFailures = 0;
      final before = live.state;
      live.add(results);
      final after = live.state;
      if (after != before) {
        if (after == LiveState.sure || after == LiveState.partial) {
          unawaited(HapticFeedback.selectionClick());
        }
      }
      setState(() {});
    } on Object {
      // A missed look; the next one tries again. Several in a row mean the
      // recognizer is broken, which the screen says.
      if (mounted && generation == _generation && ++_liveFailures == 3) {
        setState(() {});
      }
    } finally {
      _liveBusy = false;
    }
  }

  ViewFrame _viewFrame(Rect frame, Size view) => ViewFrame(
    viewWidth: view.width,
    viewHeight: view.height,
    left: frame.left,
    top: frame.top,
    width: frame.width,
    height: frame.height,
  );

  /// What's read so far no longer matches the frame.
  void _stale() {
    _generation++;
    _live?.clear();
    if (_photo != null) _schedulePhotoRead();
  }

  Future<void> _pickPhoto() async {
    if (_picking) return;
    _picking = true;
    try {
      final path = await widget.picker.pick(PhotoSource.gallery);
      if (path == null || !mounted) return;
      await _stopLive();
      if (_torch) {
        await _controller?.setFlashMode(FlashMode.off).catchError((_) {});
      }
      final photo = _Photo(path);
      setState(() {
        _photo = photo;
        _torch = false;
        _photoCandidates = const [];
      });
      _stale();
      _loadPhotoSize(photo);
    } finally {
      _picking = false;
    }
  }

  void _loadPhotoSize(_Photo photo) {
    final stream = FileImage(File(photo.path))
        .resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        if (!mounted || _photo != photo) return;
        setState(
          () => photo.size = Size(
            info.image.width.toDouble(),
            info.image.height.toDouble(),
          ),
        );
        _schedulePhotoRead();
      },
      onError: (_, _) {
        stream.removeListener(listener);
        if (!mounted || _photo != photo) return;
        setState(() => _photo = null);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.scanPhotoFailed)));
        unawaited(_startLive());
      },
    );
    stream.addListener(listener);
  }

  Future<void> _backToCamera() async {
    _photoTimer?.cancel();
    setState(() {
      _photo = null;
      _photoCandidates = const [];
      _photoReading = false;
      _photoFailed = false;
    });
    _stale();
    await _startLive();
  }

  /// The frame on the shown photo, or `null` until it can be read.
  ViewFrame? _photoFrame() {
    final photo = _photo;
    final size = photo?.size;
    final frame = _frame;
    final view = _view;
    if (photo == null || size == null || frame == null || view == null) {
      return null;
    }
    return frameOnPhoto(
      frame,
      photoRect(size, view, scale: photo.scale, offset: photo.offset),
      size,
    );
  }

  void _schedulePhotoRead() {
    _photoTimer?.cancel();
    if (widget.expectation == null) return;
    _photoTimer = Timer(photoReadDelay, () => unawaited(_readPhoto()));
  }

  Future<void> _readPhoto() async {
    final photo = _photo;
    final expectation = widget.expectation;
    final frame = _photoFrame();
    if (photo == null || expectation == null || frame == null) return;
    if (_drag != _Drag.none) return _schedulePhotoRead();
    final generation = ++_generation;
    setState(() {
      _photoReading = true;
      _photoFailed = false;
    });
    List<ReadingCandidate> candidates;
    var failed = false;
    try {
      candidates = pickReadingCandidates(
        await widget.recognizer.readThoroughly(
          photo.path,
          frame: frame,
          expectation: expectation,
        ),
        expectation,
        limit: 3,
      );
    } on Object {
      candidates = const [];
      failed = true;
    }
    if (!mounted || generation != _generation || _photo != photo) return;
    final before = liveStateOf(_photoCandidates);
    setState(() {
      _photoCandidates = candidates;
      _photoReading = false;
      _photoFailed = failed;
    });
    final after = liveStateOf(candidates);
    if (after != before &&
        (after == LiveState.sure || after == LiveState.partial)) {
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void _usePhoto() {
    final photo = _photo;
    final frame = _photoFrame();
    if (photo == null || frame == null || _photoReading) return;
    Navigator.of(context).pop(
      ScanCapture(
        photoPath: photo.path,
        originalPath: photo.path,
        frame: frame,
        candidates: _photoCandidates,
        fromGallery: true,
      ),
    );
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
    _stale();
  }

  void _startZoom(Offset focal) {
    _drag = _Drag.zoom;
    _zoomAtStart = _zoom;
    _photoScaleAtStart = _photo?.scale ?? 1;
    _photoOffsetAtStart = _photo?.offset ?? Offset.zero;
    _focalAtStart = focal;
  }

  void _onScaleStart(ScaleStartDetails details) {
    final frame = _frame;
    if (frame == null) return;
    if (details.pointerCount >= 2) {
      _startZoom(details.localFocalPoint);
      return;
    }
    final point = details.localFocalPoint;
    if (anchorFor(frame, point) case final anchor?) {
      _drag = _Drag.resize;
      _anchor = anchor;
    } else if (frame.inflate(8).contains(point)) {
      _drag = _Drag.move;
    } else if (_photo != null) {
      _drag = _Drag.pan;
    } else {
      _drag = _Drag.none;
    }
  }

  void _onScaleEnd(ScaleEndDetails details) {
    final moved = _drag != _Drag.none;
    _drag = _Drag.none;
    if (moved) _stale();
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final frame = _frame;
    final view = _view;
    if (frame == null || view == null) return;
    if (details.pointerCount >= 2 && _drag != _Drag.zoom) {
      _startZoom(details.localFocalPoint);
    }
    switch (_drag) {
      case _Drag.zoom:
        if (_photo case final photo?) {
          final scale = (_photoScaleAtStart * details.scale).clamp(1.0, 8.0);
          final center = view.center(Offset.zero);
          // Keep the point that was under the fingers under them.
          final under =
              (_focalAtStart - center - _photoOffsetAtStart) /
              _photoScaleAtStart;
          setState(() {
            photo
              ..scale = scale
              ..offset = keepPhotoInView(
                details.localFocalPoint - center - under * scale,
                view,
              );
          });
          return;
        }
        final zoom = (_zoomAtStart * details.scale).clamp(_minZoom, _maxZoom);
        if (zoom != _zoom) {
          _zoom = zoom;
          unawaited(_controller?.setZoomLevel(zoom).catchError((Object _) {}));
        }
      case _Drag.pan:
        if (_photo case final photo?) {
          setState(
            () => photo.offset = keepPhotoInView(
              photo.offset + details.focalPointDelta,
              view,
            ),
          );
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
    final state = _live?.state;
    final candidates = state == LiveState.sure || state == LiveState.partial
        ? _live!.candidates
        : const <ReadingCandidate>[];
    setState(() => _busy = true);
    await _stopLive();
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
          candidates: candidates,
        ),
      );
    } on CameraException {
      if (mounted) setState(() => _busy = false);
      await _startLive();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final controller = _controller;
    final title = widget.title;
    final subtitle = widget.subtitle;
    final photo = _photo;
    final look = _lookOf(context);
    final cameraDown = _failed && photo == null && context.isNight;
    final hint = photo != null
        ? l10n.scanPhotoHint
        : (_failed ? l10n.scanCameraFailed : l10n.scanHint);
    return Scaffold(
      backgroundColor: look.background,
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
                    icon: Icon(Symbols.close_rounded, color: look.title),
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
                              color: look.title,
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
                              color: look.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('scan.torch'),
                    tooltip: l10n.scanTorch,
                    onPressed: controller == null || photo != null
                        ? null
                        : _toggleTorch,
                    icon: Icon(
                      _torch
                          ? Symbols.flash_on_rounded
                          : Symbols.flash_off_rounded,
                      color: look.title,
                    ),
                  ),
                ],
              ),
            ),
            if (cameraDown)
              Expanded(
                child: NightStateScreen(
                  key: const Key('scan.cameraDown'),
                  icon: Symbols.videocam_off_rounded,
                  title: l10n.scanCameraTitle,
                  body: l10n.scanCameraFailed,
                  primaryLabel: l10n.scanCameraPickPhoto,
                  onPrimary: _pickPhoto,
                  secondaryLabel: l10n.scanTypeInstead,
                  onSecondary: () =>
                      Navigator.of(context).pop(const ScanTypeInstead()),
                ),
              )
            else ...[
              const SizedBox(height: 8),
              Expanded(child: _feed(context, controller)),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Text(
                  hint,
                  key: const Key('scan.hint'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: look.hint),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    if (photo == null)
                      _SideButton(
                        key: const Key('scan.gallery'),
                        icon: Symbols.photo_library_rounded,
                        tooltip: l10n.readingPhotoPick,
                        onPressed: _busy ? null : _pickPhoto,
                      )
                    else
                      _SideButton(
                        key: const Key('scan.camera'),
                        icon: Symbols.photo_camera_rounded,
                        tooltip: l10n.scanBackToCamera,
                        onPressed: _backToCamera,
                      ),
                    if (photo == null)
                      _Shutter(
                        key: const Key('scan.shoot'),
                        busy: _busy,
                        label: l10n.scanShoot,
                        onTap: controller == null ? null : _shoot,
                      )
                    else
                      _Shutter(
                        key: const Key('scan.use'),
                        busy: _photoReading || _photoFrame() == null,
                        label: l10n.scanUsePhoto,
                        icon: Symbols.check_rounded,
                        onTap: _usePhoto,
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
            onScaleEnd: _onScaleEnd,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: _lookOf(context).feed),
                if (_photo case final photo?)
                  if (photo.size case final size?)
                    Positioned.fromRect(
                      rect: photoRect(
                        size,
                        view,
                        scale: photo.scale,
                        offset: photo.offset,
                      ),
                      child: Image.file(
                        File(photo.path),
                        key: const Key('scan.photo'),
                        fit: BoxFit.fill,
                        gaplessPlayback: true,
                      ),
                    )
                  else
                    const SizedBox.shrink()
                else if (controller != null && controller.value.isInitialized)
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
                  painter: _FramePainter(
                    frame,
                    _lookOf(context),
                    sure: _liveState == LiveState.sure,
                    fresh: context.isFreshDesign,
                  ),
                ),
                if (_scanning)
                  Positioned.fromRect(
                    rect: frame,
                    child: _ScanSweep(
                      key: const Key('scan.sweep'),
                      radius: context.isFreshDesign ? 24 : 16,
                    ),
                  ),
                if (widget.expectation case final expectation?)
                  _placeReadout(
                    frame,
                    view,
                    LiveReadout(
                      state: _liveState,
                      candidate: _candidates.firstOrNull,
                      expectation: expectation,
                      failed: _photo != null
                          ? _photoFailed
                          : _liveFailures >= 3,
                      scanning: _scanning,
                      reading: _photo != null && _photoReading,
                      onTap: _photo != null ? _usePhoto : _shoot,
                    ),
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

/// Puts the live readout just under the frame, or above it when there's
/// no room below.
Widget _placeReadout(Rect frame, Size view, Widget readout) {
  const gap = 12.0;
  const height = 96.0;
  final below = frame.bottom + gap + height <= view.height - 60;
  return Positioned(
    left: 16,
    right: 16,
    top: below ? frame.bottom + gap : null,
    bottom: below ? null : view.height - frame.top + gap,
    child: Center(child: readout),
  );
}

/// What the frame reads right now: a pill with the value and how sure it
/// is, or a quiet note while nothing reads.
@visibleForTesting
class LiveReadout extends StatelessWidget {
  const new({
    required this.state,
    required this.candidate,
    required this.expectation,
    required this.onTap,
    this.failed = false,
    this.scanning = false,
    this.reading = false,
  });

  /// The recognizer broke down, which is not the same as finding nothing.
  final bool failed;

  /// A look is under way and the readout isn't settled: a spinner stands in
  /// for the icon, so the pill shows work in progress, not a stuck guess.
  final bool scanning;

  /// The look is at a gallery photo, which takes a while: the caption says
  /// so, and the value on show (if any) is from before.
  final bool reading;

  final LiveState state;
  final ReadingCandidate? candidate;
  final ReadingExpectation expectation;
  final VoidCallback onTap;

  /// The value as the drums show it: leading zeros, every fraction digit
  /// once the reading is sure; underscores for the red digits the user
  /// will type otherwise.
  String _digits(ReadingCandidate c) {
    final whole = c.value.truncate().toString().padLeft(
      expectation.digits,
      '0',
    );
    final fd = expectation.fractionDigits;
    if (fd == 0) return whole;
    // A fraction that isn't sure (the red drums are what the recognizer
    // misreads most) is left for the user, not shown as if it were read.
    if (state != LiveState.sure) return '$whole.${'_' * fd}';
    final fixed = c.value.toStringAsFixed(fd);
    return '$whole.${fixed.substring(fixed.indexOf('.') + 1)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final look = _lookOf(context);
    final c = candidate;
    final Widget child;
    if (state == LiveState.searching || c == null) {
      child = Container(
        key: const ValueKey('searching'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: look.night
              ? look.readoutIdle.withValues(alpha: 0.92)
              : Colors.black54,
          border: look.night ? Border.all(color: look.sideBorder!) : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (scanning && !failed) ...[
              _ScanSpinner(
                key: const Key('scan.live.spinner'),
                color: look.muted,
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                failed
                    ? l10n.scanLiveFailed
                    : reading && scanning
                    ? l10n.scanLiveReading
                    : l10n.scanLiveSearching,
                style: theme.textTheme.bodyMedium?.copyWith(color: look.muted),
              ),
            ),
          ],
        ),
      );
    } else {
      final sure = state == LiveState.sure;
      final partial = state == LiveState.partial;
      final fresh = context.isFreshDesign;
      // The register read below the previous reading: shown with a
      // warning, never filled in; a shot takes it to the form to decide.
      final previous = expectation.previous;
      final below = !sure && !partial && c.belowPrevious && previous != null;
      final background = look.night
          ? (sure
                ? look.readoutSure
                : partial
                ? look.readoutPartial
                : look.readoutIdle)
          : sure
          ? (fresh
                ? AppColorSchemes.accent
                : AppColorSchemes.light.primaryContainer)
          : (partial
                ? (fresh
                      ? AppColorSchemes.windowLight
                      : const Color(0xFFFFE08A))
                : Colors.black87);
      final radius = BorderRadius.circular(fresh ? 28 : 16);
      final foreground = sure || partial
          ? look.onReadout
          : look.night
          ? NightTokens.text
          : Colors.white;
      final caption = reading && scanning && !sure && !partial
          ? l10n.scanLiveReading
          : sure
          ? l10n.scanLiveSure
          : partial
          ? l10n.scanLivePartial
          : below
          ? l10n.scanLiveBelowPrevious(formatDecimal(previous, l10n.localeName))
          : l10n.scanLiveUnsure;
      child = Material(
        key: ValueKey(state),
        color: background,
        shape: look.night && !sure && !partial
            ? RoundedRectangleBorder(
                borderRadius: radius,
                side: BorderSide(color: look.sideBorder!),
              )
            : RoundedRectangleBorder(borderRadius: radius),
        child: InkWell(
          borderRadius: radius,
          onTap: sure || partial || below ? onTap : null,
          child: Padding(
            padding: fresh
                ? const EdgeInsets.fromLTRB(14, 10, 18, 10)
                : const EdgeInsets.fromLTRB(12, 6, 16, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (scanning && !sure && !partial && !below)
                  const _ScanSpinner(
                    key: Key('scan.live.spinner'),
                    color: Colors.white,
                  )
                else
                  Icon(
                    sure
                        ? Symbols.check_circle_rounded
                        : partial
                        ? Symbols.edit_rounded
                        : below
                        ? Symbols.warning_rounded
                        : Symbols.help_rounded,
                    key: below ? const Key('scan.live.below') : null,
                    color: below ? look.warning : foreground,
                    size: 22,
                  ),
                const SizedBox(width: 10),
                // Flexible: on a narrow phone or a large font the caption
                // wraps (a warning is long) instead of overflowing.
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (fresh) ...[
                        // Digits fly into drum cells in the new design.
                        _FlyingDigits(
                          _digits(c),
                          key: const Key('scan.live.value'),
                        ),
                        const SizedBox(height: 4),
                      ] else
                        Text(
                          _digits(c),
                          key: const Key('scan.live.value'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: foreground,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            letterSpacing: 1.5,
                          ),
                        ),
                      Text(
                        caption,
                        key: const Key('scan.live.caption'),
                        softWrap: true,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: foreground.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Semantics(
      liveRegion: true,
      container: true,
      child: AnimatedSwitcher(
        key: const Key('scan.live'),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        child: child,
      ),
    );
  }
}

/// A small spinner for the readout; a still search icon when the system
/// asks for no motion.
class _ScanSpinner extends StatelessWidget {
  const new({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: 22,
      child: MediaQuery.disableAnimationsOf(context)
          ? Icon(Symbols.search_rounded, color: color, size: 22)
          : Padding(
              padding: const EdgeInsets.all(2),
              child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
            ),
    ),
  );
}

/// A soft line sweeping up and down inside the frame while the camera is
/// reading, so it's clear the app is working and not stuck.
class _ScanSweep extends StatefulWidget {
  const new({required this.radius, super.key});

  final double radius;

  @override
  State<_ScanSweep> createState() => _ScanSweepState();
}

class _ScanSweepState extends State<_ScanSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _SweepPainter(Curves.easeInOut.transform(_controller.value)),
        ),
      ),
    ),
  );
}

class _SweepPainter extends CustomPainter {
  const new(this.t);

  /// 0 at the top of the frame, 1 at the bottom.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * t;
    final band = Rect.fromLTWH(0, y - 28, size.width, 56);
    canvas
      ..drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.18),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(band),
      )
      ..drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75)
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_SweepPainter old) => old.t != t;
}

/// Colors of the camera screen. It is dark in every design; in "Night" they
/// come from the theme's tokens, otherwise they are the fixed ones of the
/// mockup.
class _Look {
  const new({
    required this.night,
    required this.warning,
    required this.background,
    required this.feed,
    required this.sureCorner,
    required this.idleCorner,
    required this.muted,
    required this.hint,
    required this.title,
    required this.sideButton,
    required this.sideBorder,
    required this.readoutIdle,
    required this.readoutSure,
    required this.readoutPartial,
    required this.onReadout,
    required this.gradient,
  });

  final bool night;

  /// The warning icon on the dark readout.
  final Color warning;

  /// The screen behind the camera.
  final Color background;

  /// Shown until the camera starts.
  final Color feed;

  /// The frame's corners once the digits read surely.
  final Color sureCorner;

  /// The frame's corners while it looks.
  final Color idleCorner;

  /// Secondary text on the dark screen.
  final Color muted;
  final Color hint;
  final Color title;
  final Color sideButton;
  final Color? sideBorder;
  final Color readoutIdle;
  final Color readoutSure;
  final Color readoutPartial;

  /// Text and icons on a sure or partial readout.
  final Color onReadout;

  /// The shutter's fill; white when null.
  final Gradient? gradient;
}

_Look _lookOf(BuildContext context) {
  if (!context.isNight) {
    return const _Look(
      night: false,
      warning: Color(0xFFFFB74D),
      background: Color(0xFF0B0D0C),
      feed: Color(0xFF2A2D2C),
      sureCorner: Color(0xFF7BE0A0),
      idleCorner: Color(0xFFA8F2DB),
      muted: Color(0xFFB8C2BE),
      hint: Color(0xFFDCE3E0),
      title: Colors.white,
      sideButton: Color(0xFF262A28),
      sideBorder: null,
      readoutIdle: Colors.black87,
      readoutSure: Color(0xFFA8F2DB),
      readoutPartial: Color(0xFFFFE08A),
      onReadout: Color(0xFF0B0D0C),
      gradient: null,
    );
  }
  final n = context.night;
  return _Look(
    night: true,
    warning: n.due,
    background: n.bg,
    feed: n.surface,
    sureCorner: n.plus,
    idleCorner: n.plateFrom,
    muted: NightTokens.textMuted,
    hint: NightTokens.text,
    title: NightTokens.text,
    sideButton: n.surfaceHigh,
    sideBorder: n.borderStrong,
    readoutIdle: n.surface,
    readoutSure: n.plus,
    readoutPartial: n.due,
    onReadout: n.onPlate,
    gradient: n.plateGradient,
  );
}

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
    final look = _lookOf(context);
    final side = small ? 40.0 : 48.0;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        fixedSize: Size.square(side),
        minimumSize: Size.square(side),
        backgroundColor: small ? Colors.black54 : look.sideButton,
        foregroundColor: look.night ? NightTokens.text : Colors.white,
        disabledForegroundColor: Colors.white38,
        side: look.sideBorder == null || small
            ? null
            : BorderSide(color: look.sideBorder!),
      ),
      icon: Icon(icon, size: small ? 20 : 24),
    );
  }
}

/// The white shutter with a ring around it.
class _Shutter extends StatelessWidget {
  const new({
    required this.busy,
    required this.label,
    required this.onTap,
    this.icon,
    super.key,
  });

  final bool busy;
  final String label;
  final VoidCallback? onTap;

  /// Shown on the button, as the check that takes a gallery photo.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final look = _lookOf(context);
    final ring = look.night ? NightTokens.text : Colors.white;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: busy ? null : onTap,
        child: Container(
          width: 80,
          height: 80,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: ring, width: 3),
          ),
          // Night: the plate gradient inside the ring, a calm white
          // otherwise.
          child: Opacity(
            opacity: busy && look.night ? 0.5 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: look.gradient != null
                    ? null
                    : (busy ? Colors.white54 : Colors.white),
                gradient: look.gradient,
              ),
              child: icon == null
                  ? null
                  : Icon(
                      icon,
                      color: look.night ? look.onReadout : look.background,
                      size: 32,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dims everything outside the frame and marks its corners, which resize
/// it.
class _FramePainter extends CustomPainter {
  const new(this.frame, this.look, {this.sure = false, this.fresh = false});

  final Rect frame;
  final _Look look;

  /// The digits inside read surely: the corners light up.
  final bool sure;

  /// The new design: rounder, warm light while searching, a soft glow.
  final bool fresh;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      frame,
      Radius.circular(fresh ? 24 : 16),
    );
    // Classic: the light theme's primary container, as in the mockup; it
    // stays light on the camera in both themes. New: warm light while
    // searching, the accent once the digits read surely.
    final color = look.night
        ? (sure ? look.sureCorner : look.idleCorner)
        : fresh
        ? (sure ? AppColorSchemes.accent : AppColorSchemes.windowLight)
        : (sure ? look.sureCorner : AppColorSchemes.light.primaryContainer);
    final corner = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = sure ? 6 : 4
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
    final glow = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final arm = fresh ? 26.0 : 22.0;
    for (final (point, dx, dy) in [
      (frame.topLeft, 1.0, 1.0),
      (frame.topRight, -1.0, 1.0),
      (frame.bottomLeft, 1.0, -1.0),
      (frame.bottomRight, -1.0, -1.0),
    ]) {
      if (fresh) {
        canvas
          ..drawLine(point, point + Offset(arm * dx, 0), glow)
          ..drawLine(point, point + Offset(0, arm * dy), glow);
      }
      canvas
        ..drawLine(point, point + Offset(arm * dx, 0), corner)
        ..drawLine(point, point + Offset(0, arm * dy), corner);
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.frame != frame ||
      old.sure != sure ||
      old.fresh != fresh ||
      old.look.night != look.night;
}

/// The read value on drum cells: each digit flies up into its cell when it
/// changes. Whole digits on dark cells, fraction digits on red ones; `_`
/// is an empty red cell the user fills in.
class _FlyingDigits extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final drum = context.isNight ? NightTokens.drum : DrumColors.standard;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: drum.digit,
      fontFamily: AppFonts.ui,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final reduce = MediaQuery.disableAnimationsOf(context);
    final dot = text.indexOf('.');
    return Semantics(
      label: text.replaceAll('_', ''),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: drum.body,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < text.length; i++)
              if (text[i] == '.')
                const SizedBox(width: 3)
              else
                Container(
                  width: 20,
                  height: 28,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: dot >= 0 && i > dot ? drum.fractionCell : drum.cell,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  clipBehavior: Clip.hardEdge,
                  alignment: Alignment.center,
                  child: AnimatedSwitcher(
                    duration: reduce
                        ? Duration.zero
                        : const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutBack,
                    transitionBuilder: (child, animation) => SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 1.2),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                    child: Text(
                      text[i] == '_' ? '' : text[i],
                      key: ValueKey('$i${text[i]}'),
                      style: style,
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
