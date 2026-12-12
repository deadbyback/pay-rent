import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';

/// The loader "Оборот": the two brackets of the mark turn half a turn around
/// the center and swap sides, the equals sign stays still. A cycle is 2 s:
/// a half-turn in 0.7 s, a pause of 0.3 s, the second half-turn, a pause.
///
/// Sizes are 24 (inside a button, one color), 36 (inside a card) and 120
/// (a full screen, the two-color mark). With [color] the whole mark is one
/// color. When the system asks for no animation the mark stays still and
/// fades between 100% and 40%.
///
/// Show it only after 150 ms of waiting and keep it for at least 500 ms, so
/// a fast operation does not flash it. When the duration is known, show a
/// percentage or "3 из 12" instead. [semanticLabel] says what is going on.
class NightLoader extends StatefulWidget {
  const new({
    required this.semanticLabel,
    this.size = 36,
    this.color,
    super.key,
  }) : assert(
         size == 24 || size == 36 || size == 120,
         'the loader has three sizes: 24, 36 and 120',
       );

  final String semanticLabel;
  final double size;

  /// One color for the whole mark; null draws the two-color brand mark.
  final Color? color;

  @override
  State<NightLoader> createState() => _NightLoaderState();
}

class _NightLoaderState extends State<NightLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );
  bool? _still;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still == _still) return;
    _still = still;
    _controller
      ..stop()
      ..duration = still
          ? const Duration(seconds: 1)
          : const Duration(seconds: 2);
    if (still) {
      _controller.repeat(reverse: true);
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const _ease = Cubic(0.65, 0, 0.25, 1);

  /// Turn in half-turns: 0..0.35 first, 0.5..0.85 second, pauses between.
  static double _turns(double t) {
    if (t < 0.35) return _ease.transform(t / 0.35) * 0.5;
    if (t < 0.5) return 0.5;
    if (t < 0.85) return 0.5 + _ease.transform((t - 0.5) / 0.35) * 0.5;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final still = _still ?? false;
    return Semantics(
      label: widget.semanticLabel,
      liveRegion: true,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              return Opacity(
                opacity: still ? 1 - 0.6 * t : 1,
                child: CustomPaint(
                  size: Size.square(widget.size),
                  painter: _MarkPainter(
                    turns: still ? 0 : _turns(t),
                    color: widget.color,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The mark on a 108 grid, as in the design system.
class _MarkPainter extends CustomPainter {
  const new({required this.turns, required this.color});

  final double turns;
  final Color? color;

  static const _left = [Color(0xFFFFA17A), Color(0xFFF0507E)];
  static const _right = [Color(0xFF6FE3F0), Color(0xFF5B8CFF)];

  /// Points of the two bars of the equals sign (x, y pairs).
  static const _bars = [
    [
      40.5,
      48.2,
      41.8,
      49.7,
      43.1,
      50.5,
      44.4,
      51.0,
      45.6,
      51.3,
      46.9,
      51.1,
      48.2,
      51.0,
      49.6,
      50.8,
      51.0,
      50.6,
      52.3,
      50.5,
      53.7,
      50.3,
      55.1,
      50.1,
      56.6,
      49.9,
      58.0,
      49.7,
      59.4,
      49.4,
      60.9,
      49.2,
      62.3,
      48.6,
      63.7,
      47.9,
      65.0,
      47.1,
      66.3,
      46.1,
      67.5,
      44.6,
      66.6,
      43.5,
      65.0,
      43.0,
      63.5,
      42.6,
      62.0,
      42.4,
      60.5,
      42.1,
      59.1,
      42.2,
      57.6,
      42.4,
      56.2,
      42.6,
      54.9,
      42.8,
      53.5,
      42.9,
      52.1,
      43.1,
      50.7,
      43.3,
      49.4,
      43.4,
      48.1,
      43.5,
      46.8,
      43.7,
      45.5,
      43.8,
      44.3,
      44.0,
      43.1,
      44.7,
      42.0,
      45.6,
      41.0,
      46.7,
      40.5,
      47.8,
    ],
    [
      40.5,
      63.4,
      41.8,
      64.9,
      43.1,
      65.6,
      44.4,
      66.2,
      45.7,
      66.4,
      47.0,
      66.3,
      48.3,
      66.1,
      49.6,
      65.9,
      51.0,
      65.8,
      52.4,
      65.6,
      53.8,
      65.3,
      55.2,
      65.1,
      56.6,
      64.9,
      58.0,
      64.7,
      59.5,
      64.5,
      60.9,
      64.2,
      62.3,
      63.6,
      63.7,
      62.9,
      65.0,
      62.1,
      66.3,
      61.1,
      67.5,
      59.6,
      66.6,
      58.5,
      65.0,
      58.0,
      63.5,
      57.6,
      62.0,
      57.4,
      60.5,
      57.2,
      59.0,
      57.2,
      57.6,
      57.5,
      56.2,
      57.7,
      54.8,
      57.9,
      53.4,
      58.1,
      52.1,
      58.2,
      50.7,
      58.4,
      49.4,
      58.6,
      48.0,
      58.7,
      46.8,
      58.9,
      45.5,
      59.0,
      44.3,
      59.2,
      43.1,
      60.0,
      42.0,
      60.8,
      41.0,
      61.9,
      40.5,
      63.0,
    ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 108;
    canvas
      ..save()
      ..scale(scale);

    final bar = Paint()..color = color ?? NightTokens.text;
    for (final points in _bars) {
      final path = Path()..moveTo(points[0], points[1]);
      for (var i = 2; i < points.length; i += 2) {
        path.lineTo(points[i], points[i + 1]);
      }
      canvas.drawPath(path..close(), bar);
    }

    canvas
      ..save()
      ..translate(54, 54)
      ..rotate(turns * 2 * math.pi)
      ..translate(-54, -54);
    Paint stroke(List<Color> gradient, double x) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..shader = color != null
          ? null
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradient,
            ).createShader(Rect.fromLTWH(x, 27, 26, 54))
      ..color = color ?? gradient.first;
    canvas
      ..drawPath(
        Path()
          ..moveTo(41, 27)
          ..cubicTo(24, 42, 24, 66, 41, 81),
        stroke(_left, 24),
      )
      ..drawPath(
        Path()
          ..moveTo(67, 27)
          ..cubicTo(84, 42, 84, 66, 67, 81),
        stroke(_right, 67),
      )
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.turns != turns || old.color != color;
}
