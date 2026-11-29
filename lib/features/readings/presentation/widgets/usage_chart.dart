import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';

/// Bars of consumption per reading, in the utility's accent color.
class UsageChart extends StatelessWidget {
  const new({
    required this.history,
    required this.color,
    this.maxBars = 12,
    super.key,
  });

  /// Oldest first; the latest [maxBars] are drawn.
  final List<ReadingUsage> history;
  final Color color;
  final int maxBars;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final shown = history.length > maxBars
        ? history.sublist(history.length - maxBars)
        : history;
    final values = [for (final h in shown) h.total.toDouble()];
    final labels = [
      for (final h in shown) DateFormat.MMM(locale).format(h.reading.takenAt),
    ];
    return Semantics(
      label: labels.join(', '),
      child: SizedBox(
        height: 140,
        child: CustomPaint(
          painter: _BarsPainter(
            values: values,
            labels: labels,
            color: color,
            labelStyle: theme.textTheme.labelSmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            baseline: theme.colorScheme.outlineVariant,
            textDirection: Directionality.of(context),
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  new({
    required this.values,
    required this.labels,
    required this.color,
    required this.labelStyle,
    required this.baseline,
    required this.textDirection,
  });

  final List<double> values;
  final List<String> labels;
  final Color color;
  final TextStyle labelStyle;
  final Color baseline;
  final TextDirection textDirection;

  static const _labelHeight = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final chartHeight = size.height - _labelHeight;
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final slot = size.width / values.length;
    final barWidth = (slot * 0.6).clamp(4.0, 28.0);
    final bar = Paint()..color = color;

    for (var i = 0; i < values.length; i++) {
      final ratio = maxValue <= 0 ? 0.0 : (values[i] / maxValue).clamp(0, 1);
      final height = (chartHeight - 4) * ratio;
      final left = slot * i + (slot - barWidth) / 2;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, chartHeight - height, barWidth, height),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        bar,
      );
      final label = TextPainter(
        text: TextSpan(text: labels[i], style: labelStyle),
        textDirection: textDirection,
        maxLines: 1,
      )..layout(maxWidth: slot);
      label.paint(
        canvas,
        Offset(slot * i + (slot - label.width) / 2, chartHeight + 4),
      );
    }
    canvas.drawLine(
      Offset(0, chartHeight),
      Offset(size.width, chartHeight),
      Paint()
        ..color = baseline
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.values != values || old.color != color || old.labels != labels;
}
