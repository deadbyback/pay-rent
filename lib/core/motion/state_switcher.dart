import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/motion/motion.dart';

/// Cross-fades when a screen moves between loading, empty, error and
/// content, so data appears smoothly instead of popping in.
///
/// [state] names the kind of content and defaults to the type of [child];
/// updates within the same kind are not animated.
class StateSwitcher extends StatelessWidget {
  const new({required this.child, this.state, super.key});

  final Object? state;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Motion.of(context, Motion.medium),
    switchInCurve: Motion.emphasizedDecelerate,
    switchOutCurve: Motion.emphasizedAccelerate,
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.topCenter,
      children: [...previous, ?current],
    ),
    child: KeyedSubtree(
      key: ValueKey(state ?? child.runtimeType),
      child: child,
    ),
  );
}
