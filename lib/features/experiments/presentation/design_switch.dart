import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';

/// Shows [classic] or [fresh], whichever design is in effect.
class DesignSwitch extends ConsumerWidget {
  const new({required this.classic, required this.fresh, super.key});

  final Widget classic;
  final Widget fresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(designControllerProvider.select((s) => s.design)) ==
          UiDesign.fresh
      ? fresh
      : classic;
}
