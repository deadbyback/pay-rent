import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';

/// The total plate of the main screen ("Night" design): the amount still to
/// pay, a line under it and one progress segment per meter.
///
/// All content is `onPlate` on the role's gradient. The amount never wraps:
/// a long one scales down to fit instead.
class NightPlate extends StatelessWidget {
  const new({
    required this.label,
    required this.amount,
    this.details,
    this.progressCaption,
    this.segmentsDone = 0,
    this.segmentsTotal = 0,
    this.trailing,
    super.key,
  }) : assert(
         segmentsDone >= 0 && segmentsDone <= segmentsTotal,
         'done segments must be within the total',
       );

  /// Small line above the amount, for example "Декабрь 2026 · Черновик".
  final String label;

  /// The formatted amount, for example "19 279,16 ₴".
  final String amount;

  /// Line under the amount, for example "Оплачено 15 000 ₴ из 19 280 ₴".
  final String? details;

  /// Caption above the segments, for example "Снято 3 из 4". The count is
  /// said in words, so the segments are never the only cue.
  final String? progressCaption;

  final int segmentsDone;
  final int segmentsTotal;

  /// Optional widget at the end of the label row, for example a status chip.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final theme = Theme.of(context);
    final onPlate = night.onPlate;
    final caption = theme.textTheme.bodySmall!.copyWith(color: onPlate);
    return Semantics(
      container: true,
      label: [label, amount, ?details, ?progressCaption].join('. '),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: night.plateGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                // A white disc at 14% bleeds off the top right corner.
                const Positioned(
                  top: -48,
                  right: -40,
                  child: SizedBox.square(
                    dimension: 160,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0x24FFFFFF),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(label, style: caption)),
                          ?trailing,
                        ],
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          amount,
                          maxLines: 1,
                          softWrap: false,
                          style: context.appTextStyles.amountDisplay.copyWith(
                            color: onPlate,
                          ),
                        ),
                      ),
                      if (details != null) ...[
                        const SizedBox(height: 4),
                        Text(details!, style: caption),
                      ],
                      if (segmentsTotal > 0) ...[
                        const SizedBox(height: 16),
                        if (progressCaption != null)
                          Text(
                            progressCaption!,
                            style: caption.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        const SizedBox(height: 8),
                        _Segments(
                          done: segmentsDone,
                          total: segmentsTotal,
                          color: onPlate,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One segment per meter: done is solid, waiting is a 1.5 px outline.
class _Segments extends StatelessWidget {
  const new({required this.done, required this.total, required this.color});

  final int done;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              key: ValueKey(i < done ? 'segment-done' : 'segment-waiting'),
              height: 8,
              decoration: BoxDecoration(
                color: i < done ? color : null,
                border: i < done ? null : Border.all(color: color, width: 1.5),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
