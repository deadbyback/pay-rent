import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/widgets/night/app_mark.dart';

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
                  painter: AppMarkPainter(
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
