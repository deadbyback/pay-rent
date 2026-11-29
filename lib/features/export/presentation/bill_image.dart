import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';
import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/export/presentation/bill_texts.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_type_style.dart';

/// The bill as a compact picture for messengers (FR-23), always in the
/// light palette. With [photos], each meter shows a thumbnail.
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
    data: AppTheme.light,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final l10n = texts.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final muted = textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant);
    final s = document.statement;
    final meters = {for (final r in document.readings) r.meter.id: r.meter};
    final payment = texts.payment(s);
    final property = document.property;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: Text(
        text,
        style: textTheme.titleSmall?.copyWith(color: colors.primary),
      ),
    );

    return DefaultTextStyle(
      style: textTheme.bodyMedium!.copyWith(color: colors.onSurface),
      child: Container(
        color: colors.surface,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n.statementTotal,
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        texts.money.format(s.total),
                        style: context.appTextStyles.amountRow.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (s.isDraft)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1D6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(l10n.docDraft, style: textTheme.bodySmall),
              ),
            heading(l10n.docCharges),
            for (final line in s.lines)
              _Row(
                dot: _accent(meters[line.meterId], colors),
                title: line.title,
                detail: texts.lineDetail(line),
                detailColor: line.issue == null ? null : colors.error,
                trailing: texts.lineTotal(line),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.statementTotal,
                      style: textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    texts.money.format(s.total),
                    style: context.appTextStyles.amountRow.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (payment != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  payment,
                  style: textTheme.bodySmall?.copyWith(
                    color: s.needsPayment
                        ? colors.error
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            if (document.readings.isNotEmpty) ...[
              heading(l10n.docReadings),
              for (final r in document.readings)
                _Row(
                  dot: _accent(r.meter, colors),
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
            const SizedBox(height: 16),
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

  static Color _accent(Meter? meter, ColorScheme colors) =>
      meter?.type.palette(UtilityColors.light).accent ??
      colors.onSurfaceVariant;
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
