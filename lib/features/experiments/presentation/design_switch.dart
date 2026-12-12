import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/night_design.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';

/// Shows [classic] or [fresh], whichever design is in effect.
class DesignSwitch extends ConsumerWidget {
  const new({
    required this.classic,
    required this.fresh,
    this.night,
    super.key,
  });

  final Widget classic;
  final Widget fresh;

  /// The "Night" version; without one "Night" shows [fresh].
  final Widget? night;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNight = ref.watch(nightDesignProvider);
    if (isNight) return night ?? fresh;
    return ref.watch(designControllerProvider.select((s) => s.design)) ==
            UiDesign.fresh
        ? fresh
        : classic;
  }
}
