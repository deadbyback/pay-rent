import 'package:material_ui/material_ui.dart';

/// One bar of [MonthBarsChart]: stacked parts, bottom first.
class StackedBar {
  const new({required this.label, required this.parts});

  final String label;
  final List<(double, Color)> parts;

  double get total => parts.fold(0, (sum, p) => sum + p.$1);
}

/// Stacked bars per month with a dashed line at [average].
class MonthBarsChart extends StatelessWidget {
  const new({
    required this.bars,
    required this.average,
    required this.semanticLabel,
    this.height = 200,
    super.key,
  });

  final List<StackedBar> bars;
  final double average;
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        height: height,
        child: CustomPaint(
          size: Size.infinite,
          painter: _StackedPainter(
            bars: bars,
            average: average,
            labelStyle: theme.textTheme.labelSmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            lineColor: theme.colorScheme.onSurface,
            baseline: theme.colorScheme.outlineVariant,
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _StackedPainter extends CustomPainter {
  new({
    required this.bars,
    required this.average,
    required this.labelStyle,
    required this.lineColor,
    required this.baseline,
    required this.textDirection,
  });

  final List<StackedBar> bars;
  final double average;
  final TextStyle labelStyle;
  final Color lineColor;
  final Color baseline;
  final TextDirection textDirection;

  static const _labelHeight = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    final chartHeight = size.height - _labelHeight;
    var maxValue = average;
    for (final b in bars) {
      if (b.total > maxValue) maxValue = b.total;
    }
    final slot = size.width / bars.length;
    final barWidth = (slot * 0.6).clamp(3.0, 28.0);
    // Labels thin out so they never overlap.
    final every = (36 / slot).ceil().clamp(1, bars.length);
    double y(double value) => maxValue <= 0
        ? chartHeight
        : chartHeight - (chartHeight - 4) * value / maxValue;

    for (var i = 0; i < bars.length; i++) {
      final left = slot * i + (slot - barWidth) / 2;
      var bottom = 0.0;
      final parts = bars[i].parts.where((p) => p.$1 > 0).toList();
      for (final (j, (value, color)) in parts.indexed) {
        final top = bottom + value;
        final rect = Rect.fromLTRB(left, y(top), left + barWidth, y(bottom));
        final last = j == parts.length - 1;
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: last ? const Radius.circular(4) : Radius.zero,
            topRight: last ? const Radius.circular(4) : Radius.zero,
          ),
          Paint()..color = color,
        );
        bottom = top;
      }
      if (i % every == (bars.length - 1) % every) {
        final label = TextPainter(
          text: TextSpan(text: bars[i].label, style: labelStyle),
          textDirection: textDirection,
          maxLines: 1,
        )..layout();
        label.paint(
          canvas,
          Offset(slot * i + (slot - label.width) / 2, chartHeight + 4),
        );
      }
    }
    canvas.drawLine(
      Offset(0, chartHeight),
      Offset(size.width, chartHeight),
      Paint()
        ..color = baseline
        ..strokeWidth = 1,
    );
    if (average > 0) {
      final line = Paint()
        ..color = lineColor
        ..strokeWidth = 1.5;
      final ay = y(average);
      for (var x = 0.0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, ay), Offset(x + 4, ay), line);
      }
    }
  }

  @override
  bool shouldRepaint(_StackedPainter old) =>
      old.bars != bars || old.average != average || old.lineColor != lineColor;
}
