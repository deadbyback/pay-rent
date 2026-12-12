import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/export/presentation/bill_texts.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_type_style.dart';

/// The bill as a compact picture for messengers (FR-23), always in the
/// Brand theme, whoever sends it: a ticket with the lines and the readings,
/// closed by the total plate. With [photos], each meter shows a thumbnail.
class BillImage extends StatelessWidget {
  const new({
    required this.document,
    required this.texts,
    required this.createdAt,
    this.photos = true,
    super.key,
  });

  final BillDocument document;
  final BillTexts texts;
  final DateTime createdAt;
  final bool photos;

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.night(NightTokens.brand),
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final l10n = texts.l10n;
    const brand = NightTokens.brand;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final onPlate = brand.onPlate;
    final muted = textTheme.bodySmall?.copyWith(color: NightTokens.textMuted);
    final s = document.statement;
    final meters = {for (final r in document.readings) r.meter.id: r.meter};
    final payment = texts.payment(s);
    final property = document.property;
    final withPhotos =
        photos && document.readings.any((r) => r.photos.isNotEmpty);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: Text(
        text,
        style: textTheme.titleSmall?.copyWith(color: brand.plateFrom),
      ),
    );

    return DefaultTextStyle(
      style: textTheme.bodyMedium!.copyWith(color: NightTokens.text),
      child: Container(
        color: brand.bg,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              decoration: BoxDecoration(
                color: brand.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    texts.period(s),
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(l10n.docSubtitle, style: muted),
                  const SizedBox(height: 8),
                  Text(property.name, style: textTheme.titleSmall),
                  if (property.address case final address?
                      when address.isNotEmpty)
                    Text(address, style: muted),
                  if (s.isDraft)
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: brand.due, width: 1.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(l10n.docDraft, style: textTheme.bodySmall),
                    ),
                  heading(l10n.docCharges),
                  for (final line in s.lines)
                    _Row(
                      dot: _accent(meters[line.meterId]),
                      title: line.title,
                      detail: texts.lineDetail(line),
                      detailColor: line.issue == null ? null : brand.danger,
                      trailing: texts.lineTotal(line),
                    ),
                  if (document.readings.isNotEmpty) ...[
                    heading(l10n.docReadings),
                    for (final r in document.readings)
                      _Row(
                        dot: _accent(r.meter),
                        title: texts.meterName(r.meter),
                        detail:
                            '${texts.values(r.previous, r.previousNight)}'
                            ' (${texts.shortDate(r.previousDate)})'
                            ' → '
                            '${texts.values(r.current, r.currentNight)}'
                            ' (${texts.shortDate(r.currentDate)})',
                        trailing: texts.usage(r),
                        thumbnail: photos ? r.photos.firstOrNull?.path : null,
                      ),
                  ],
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: brand.plateGradient,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.statementTotal,
                      style: textTheme.labelLarge?.copyWith(color: onPlate),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        texts.money.format(s.total),
                        style: context.appTextStyles.amountDisplay.copyWith(
                          color: onPlate,
                        ),
                      ),
                    ),
                    if (payment != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          payment,
                          style: textTheme.bodyMedium?.copyWith(
                            color: onPlate,
                            fontWeight: s.needsPayment
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    if (withPhotos)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          l10n.docPhotosAttached(
                            document.readings.fold<int>(
                              0,
                              (n, r) => n + r.photos.length,
                            ),
                          ),
                          style: textTheme.bodySmall?.copyWith(color: onPlate),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.docMadeWith(texts.date(createdAt)),
              style: muted,
              textAlign: TextAlign.end,
            ),
          ],
        ),
      ),
    );
  }

  static Color _accent(Meter? meter) =>
      meter?.type.palette(NightTokens.brand.utilityColors).accent ??
      NightTokens.textMuted;
}

class _Row extends StatelessWidget {
  const new({
    required this.dot,
    required this.title,
    required this.detail,
    required this.trailing,
    this.detailColor,
    this.thumbnail,
  });

  final Color dot;
  final String title;
  final String detail;
  final Color? detailColor;
  final String trailing;
  final String? thumbnail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (thumbnail case final path?)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(
                  File(path),
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  cacheWidth: 192,
                  errorBuilder: (_, _, _) => const SizedBox(width: 48),
                ),
              ),
            )
          else
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 6, right: 10),
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.bodyMedium),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: detailColor ?? colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailing,
            textAlign: TextAlign.end,
            style: context.appTextStyles.amountRow,
          ),
        ],
      ),
    );
  }
}
