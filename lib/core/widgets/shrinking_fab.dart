import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/motion/motion.dart';

/// An extended FAB that folds to its icon while the list under it scrolls
/// down and opens again when it scrolls back up.
///
/// Wrap the screen body in [ShrinkingFab.scope] with the same notifier as
/// [extended].
class ShrinkingFab extends StatelessWidget {
  const new({
    required this.extended,
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final ValueListenable<bool> extended;
  final Widget icon;
  final String label;
  final VoidCallback onPressed;

  /// Listens to the scrolling in [child] and updates [extended].
  static Widget scope({
    required ValueNotifier<bool> extended,
    required Widget child,
  }) => NotificationListener<UserScrollNotification>(
    onNotification: (notification) {
      if (notification.depth == 0) {
        switch (notification.direction) {
          case ScrollDirection.reverse:
            extended.value = false;
          case ScrollDirection.forward:
            extended.value = true;
          case ScrollDirection.idle:
            break;
        }
      }
      return false;
    },
    child: child,
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: extended,
    builder: (context, isExtended, _) => FloatingActionButton.extended(
      onPressed: onPressed,
      tooltip: isExtended ? null : label,
      icon: icon,
      extendedIconLabelSpacing: 0,
      extendedPadding: const EdgeInsetsDirectional.only(start: 16, end: 16),
      label: AnimatedSize(
        duration: Motion.of(context, Motion.medium),
        curve: Motion.standard,
        child: isExtended
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, end: 4),
                child: Text(label),
              )
            : const SizedBox.shrink(),
      ),
    ),
  );
}
