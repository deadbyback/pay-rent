import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/motion/motion.dart';

/// Android's own screen transition (fade forwards, with predictive back
/// following the gesture), switched off when the system asks to remove
/// animations.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const new();

  static const _platform = PredictiveBackPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _platform.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _platform.reverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) return child;
    return _platform.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

/// Fade through between the bottom navigation tabs: the new tab fades in
/// and grows slightly from 96%, as Material 3 does for peer destinations.
class FadeThroughOnChange extends StatefulWidget {
  const new({required this.index, required this.child, super.key});

  /// The selected tab. The animation plays each time it changes.
  final int index;
  final Widget child;

  @override
  State<FadeThroughOnChange> createState() => _FadeThroughOnChangeState();
}

class _FadeThroughOnChangeState extends State<FadeThroughOnChange>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Motion.medium,
    value: 1,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Motion.emphasizedDecelerate,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.96,
    end: 1,
  ).animate(_curve);

  @override
  void didUpdateWidget(FadeThroughOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index && !Motion.reduced(context)) {
      _controller.forward(from: 0);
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
    child: ScaleTransition(scale: _scale, child: widget.child),
  );
}
