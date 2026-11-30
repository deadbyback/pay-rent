import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/motion/motion.dart';

/// Fades a list item in and lifts it 16 px when it first appears, a little
/// after the item before it.
///
/// Only the first [maxStaggered] items wait for their turn, so a long list
/// is never slow to fill.
class Entrance extends StatefulWidget {
  const new({
    required this.child,
    this.index = 0,
    this.maxStaggered = 6,
    super.key,
  });

  final Widget child;

  /// Position in the list, for the delay.
  final int index;
  final int maxStaggered;

  static const _step = Duration(milliseconds: 40);

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curve;
  late final Animation<Offset> _offset;
  var _started = false;

  @override
  void initState() {
    super.initState();
    // The delay is the start of one longer animation rather than a timer,
    // so nothing is left pending when the item goes away.
    final staggered = widget.index.clamp(0, widget.maxStaggered);
    final delay = Entrance._step * staggered;
    final total = delay + Motion.medium;
    _controller = AnimationController(vsync: this, duration: total);
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: Motion.emphasizedDecelerate,
      ),
    );
    _offset = Tween(
      begin: const Offset(0, 16),
      end: Offset.zero,
    ).animate(_curve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context) || widget.index > widget.maxStaggered) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: AnimatedBuilder(
      animation: _offset,
      builder: (context, child) =>
          Transform.translate(offset: _offset.value, child: child),
      child: widget.child,
    ),
  );
}
