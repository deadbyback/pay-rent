import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Other values the recognizer found, to swap in with a tap. Hidden when
/// it found just one: the drum already shows it.
class ReadingAlternatives extends StatelessWidget {
  const new({
    super.key,
    required this.keyPrefix,
    required this.candidates,
    required this.selected,
    required this.onPick,
  });

  final String keyPrefix;
  final List<ReadingCandidate> candidates;

  /// The field's text: its chip shows as chosen.
  final String selected;
  final ValueChanged<ReadingCandidate> onPick;

  @override
  Widget build(BuildContext context) {
    if (candidates.length < 2) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.scanRecognized,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          for (final (i, c) in candidates.indexed)
            ChoiceChip(
              key: Key('$keyPrefix.$i'),
              label: Text(formatDecimal(c.value, locale)),
              selected: c.value.toString() == selected,
              onSelected: (_) => onPick(c),
            ),
        ],
      ),
    );
  }
}
