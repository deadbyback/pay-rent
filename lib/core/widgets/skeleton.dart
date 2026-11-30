import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/motion/motion.dart';

/// Placeholder cards shown while a screen loads.
///
/// Local data usually arrives within a frame or two, so the placeholders
/// stay hidden for the first 150 ms and only fade in when loading is
/// actually noticeable. They pulse softly a few times, then hold still.
class SkeletonList extends StatefulWidget {
  const new({
    this.itemCount = 3,
    this.itemHeight = 112,
    this.padding = const EdgeInsets.all(16),
    this.header = false,
    super.key,
  });

  final int itemCount;
  final double itemHeight;
  final EdgeInsetsGeometry padding;

  /// A taller first card, like the month total.
  final bool header;

  static const _delay = Duration(milliseconds: 150);
  static const _pulse = Duration(milliseconds: 900);
  static const _pulses = 6;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with TickerProviderStateMixin {
  late final _reveal = AnimationController(
    vsync: this,
    duration: SkeletonList._delay + Motion.medium,
  );
  late final _opacity = CurvedAnimation(
    parent: _reveal,
    curve: Interval(
      SkeletonList._delay.inMicroseconds /
          (SkeletonList._delay + Motion.medium).inMicroseconds,
      1,
    ),
  );
  late final _pulse = AnimationController(
    vsync: this,
    duration: SkeletonList._pulse,
  );
  late final _shade = CurvedAnimation(parent: _pulse, curve: Curves.easeInOut);
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      // Still wait out the delay, but appear without pulsing.
      _reveal.forward();
      return;
    }
    _reveal.forward().whenCompleteOrCancel(() {
      if (mounted) {
        // A finite number of pulses: a stuck screen does not keep
        // the GPU busy.
        _pulse.repeat(reverse: true, count: SkeletonList._pulses);
      }
    });
  }

  @override
  void dispose() {
    _opacity.dispose();
    _shade.dispose();
    _reveal.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final low = scheme.surfaceContainerLow;
    final high = scheme.surfaceContainerHighest;
    Widget block(double height, double radius) => AnimatedBuilder(
      animation: _shade,
      builder: (context, _) => Container(
        height: height,
        decoration: BoxDecoration(
          color: Color.lerp(high, low, _shade.value),
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );

    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _opacity,
        child: ListView(
          padding: widget.padding,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            if (widget.header) ...[block(168, 24), const SizedBox(height: 16)],
            for (var i = 0; i < widget.itemCount; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              block(widget.itemHeight, 16),
            ],
          ],
        ),
      ),
    );
  }
}
