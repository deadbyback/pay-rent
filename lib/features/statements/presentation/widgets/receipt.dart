import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/color_schemes.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/motion/motion.dart';
import 'package:pay_rent/core/widgets/amount_text.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/night_bills_screen.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/statements/presentation/widgets/status_chip.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Colors of the receipt: black in the light theme, white in the dark one,
/// and the Brand theme in "Night".
@immutable
class ReceiptColors {
  const new({
    required this.paper,
    required this.ink,
    required this.muted,
    required this.rule,
    required this.error,
    required this.action,
  });

  factory of(BuildContext context) => context.isNight
      ? ReceiptColors(
          // The receipt is always in the Brand theme, whoever sends it.
          paper: NightTokens.brand.surface,
          ink: NightTokens.text,
          muted: NightTokens.textMuted,
          rule: NightTokens.brand.borderStrong,
          error: NightTokens.brand.danger,
          action: NightTokens.brand.plateFrom,
        )
      : Theme.of(context).brightness == Brightness.light
      ? const ReceiptColors(
          paper: Color(0xFF16191F),
          ink: Color(0xFFF2F2EF),
          muted: Color(0x99F2F2EF),
          rule: Color(0xFF4A4D55),
          error: Color(0xFFFFB4AB),
          action: AppColorSchemes.accent,
        )
      : const ReceiptColors(
          paper: Color(0xFFF6F5F1),
          ink: Color(0xFF111111),
          muted: Color(0x99111111),
          rule: Color(0xFFC9C7C0),
          error: Color(0xFFB3261E),
          action: Color(0xFF111111),
        );

  final Color paper;
  final Color ink;
  final Color muted;
  final Color rule;
  final Color error;
  final Color action;
}

/// A month's bill as a ticket: the total and lines on top, then a
/// perforation, then the stub with what is paid and left.
///
/// Pulling the stub down calls [onTear], which shares the bill.
class BillReceipt extends StatefulWidget {
  const new({
    required this.statement,
    required this.lines,
    this.title,
    this.onTear,
    super.key,
  });

  final Statement statement;

  /// Rows of the bill, usually [ReceiptLine]s.
  final List<Widget> lines;

  /// Small caps at the top, such as the property name.
  final String? title;
  final VoidCallback? onTear;

  @override
  State<BillReceipt> createState() => _BillReceiptState();
}

class _BillReceiptState extends State<BillReceipt> {
  /// How far the stub is pulled down.
  double _pull = 0;

  static const _tearAt = 72.0;

  @override
  Widget build(BuildContext context) {
    if (context.isNight) return _buildNight(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = ReceiptColors.of(context);
    final s = widget.statement;
    final money = MoneyFormat(l10n.localeName);
    final missing = s.lines.where((l) => l.issue != null).length;
    final estimate = s.isDraft && missing > 0;
    final caps = theme.textTheme.labelSmall?.copyWith(
      color: c.muted,
      letterSpacing: 1,
      fontWeight: FontWeight.w600,
    );
    final top = Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (widget.title ?? l10n.periodName(s.period)).toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: caps,
                ),
              ),
              StatusChip(s, draftColor: c.muted),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            estimate ? l10n.statementEstimate : l10n.statementTotal,
            style: theme.textTheme.labelLarge?.copyWith(color: c.muted),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: s.total.minor.toDouble()),
            duration: Motion.of(context, Motion.extraLong),
            curve: Motion.emphasizedDecelerate,
            builder: (context, minor, _) => AmountText(
              money.format(Money.minor(minor.round())),
              key: const Key('statement.totalAmount'),
              style: context.appTextStyles.amountDisplay.copyWith(color: c.ink),
            ),
          ),
          const SizedBox(height: 12),
          CustomPaint(
            size: const Size.fromHeight(1),
            painter: _DashPainter(c.rule, dash: 4, gap: 4),
          ),
          const SizedBox(height: 4),
          ...widget.lines,
        ],
      ),
    );
    final stub = GestureDetector(
      key: const Key('bill.stub'),
      onVerticalDragUpdate: widget.onTear == null
          ? null
          : (d) => setState(
              () => _pull = (_pull + d.delta.dy).clamp(0, _tearAt * 1.4),
            ),
      onVerticalDragEnd: widget.onTear == null
          ? null
          : (_) {
              if (_pull >= _tearAt) widget.onTear!();
              setState(() => _pull = 0);
            },
      child: Transform.translate(
        offset: Offset(0, _pull),
        child: Transform.rotate(
          angle: _pull / _tearAt * 0.02,
          alignment: AlignmentDirectional.topStart,
          child: Column(
            children: [
              _Perforation(colors: c),
              _Stub(statement: s, colors: c, missing: missing),
              SizedBox(
                height: 5,
                width: double.infinity,
                child: CustomPaint(painter: _TeethPainter(c.paper)),
              ),
            ],
          ),
        ),
      ),
    );
    return Column(
      key: const Key('statement.total'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [top, stub],
    );
  }

  /// "Night": the lines on a ticket, closed by the Brand total plate.
  Widget _buildNight(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = ReceiptColors.of(context);
    final s = widget.statement;
    final missing = s.lines.where((l) => l.issue != null).length;
    final top = Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title ?? l10n.periodName(s.period),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(color: c.ink),
                ),
              ),
              NightBillStatus(s),
            ],
          ),
          const SizedBox(height: 8),
          ...widget.lines,
        ],
      ),
    );
    final stub = GestureDetector(
      key: const Key('bill.stub'),
      onVerticalDragUpdate: widget.onTear == null
          ? null
          : (d) => setState(
              () => _pull = (_pull + d.delta.dy).clamp(0, _tearAt * 1.4),
            ),
      onVerticalDragEnd: widget.onTear == null
          ? null
          : (_) {
              if (_pull >= _tearAt) widget.onTear!();
              setState(() => _pull = 0);
            },
      child: Transform.translate(
        offset: Offset(0, _pull),
        child: Column(
          children: [
            _Perforation(colors: c),
            _NightTotal(statement: s, missing: missing),
          ],
        ),
      ),
    );
    return Column(
      key: const Key('statement.total'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [top, stub],
    );
  }
}

/// The Brand plate that closes the night receipt: the total, what is paid
/// and what is left.
class _NightTotal extends StatelessWidget {
  const new({required this.statement, required this.missing});

  final Statement statement;
  final int missing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    const brand = NightTokens.brand;
    final onPlate = brand.onPlate;
    final s = statement;
    final money = MoneyFormat(l10n.localeName);
    final dates = DateFormat.yMMMd(l10n.localeName);
    final state = s.paymentState;
    final estimate = s.isDraft && missing > 0;
    final body = theme.textTheme.bodySmall?.copyWith(color: onPlate);
    final note = switch (s) {
      _ when missing > 0 => l10n.statementLinesMissing(missing),
      Statement(paidAt: final at?) => l10n.statementLastPayment(
        dates.format(at),
      ),
      Statement(closedAt: final at?) => l10n.statementClosedOn(
        dates.format(at.toLocal()),
      ),
      _ => null,
    };
    final balance = switch (state) {
      PaymentState.unpaid || PaymentState.underpaid => l10n.statementLeftToPay(
        money.format(s.balance),
      ),
      PaymentState.overpaid => l10n.statementOverpaidBy(
        money.format(-s.balance),
      ),
      PaymentState.paid => l10n.billStubSettled,
      null => null,
    };
    final share = s.total.minor <= 0
        ? 0.0
        : (s.paidTotal.minor / s.total.minor).clamp(0.0, 1.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: brand.plateGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              estimate ? l10n.statementEstimate : l10n.statementTotal,
              style: theme.textTheme.labelLarge?.copyWith(color: onPlate),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(end: s.total.minor.toDouble()),
              duration: Motion.of(context, Motion.extraLong),
              curve: Motion.emphasizedDecelerate,
              builder: (context, minor, _) => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: AmountText(
                  money.format(Money.minor(minor.round())),
                  key: const Key('statement.totalAmount'),
                  style: context.appTextStyles.amountDisplay.copyWith(
                    color: onPlate,
                  ),
                ),
              ),
            ),
            if (state != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  key: const Key('statement.paymentBar'),
                  height: 6,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ColoredBox(
                          color: onPlate.withValues(alpha: 0.2),
                        ),
                      ),
                      Positioned.fill(
                        child: FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: share,
                          child: ColoredBox(color: onPlate),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.statementPaidOf(
                  money.format(s.paidTotal),
                  money.format(s.total),
                ),
                key: const Key('statement.paidOf'),
                style: body,
              ),
              if (balance != null)
                Text(
                  balance,
                  key: const Key('statement.balance'),
                  style: body?.copyWith(fontWeight: FontWeight.w700),
                ),
            ],
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(note, style: body),
              ),
            if (state == null && note == null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.statementAdjustHint, style: body),
              ),
          ],
        ),
      ),
    );
  }
}

/// One row of the receipt: title and detail on the left, amount or a
/// fix on the right.
class ReceiptLine extends StatelessWidget {
  const new({
    required this.title,
    required this.trailing,
    this.details = const [],
    this.onTap,
    super.key,
  });

  final String title;
  final List<Widget> details;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = ReceiptColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DefaultTextStyle.merge(
                style: theme.textTheme.bodySmall?.copyWith(color: c.muted),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: c.ink,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    ...details,
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            DefaultTextStyle.merge(
              style: context.appTextStyles.amountRow.copyWith(color: c.ink),
              child: trailing,
            ),
          ],
        ),
      ),
    );
  }
}

/// The dotted tear line with half-round notches cut into both edges.
class _Perforation extends StatelessWidget {
  const new({required this.colors});

  final ReceiptColors colors;

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    return SizedBox(
      height: 22,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: ColoredBox(color: colors.paper)),
          for (final start in [true, false])
            PositionedDirectional(
              start: start ? -11 : null,
              end: start ? null : -11,
              top: 0,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          Positioned(
            left: 20,
            right: 20,
            top: 10,
            child: CustomPaint(
              size: const Size.fromHeight(2),
              painter: _DashPainter(colors.rule, dash: 2, gap: 4, width: 2),
            ),
          ),
        ],
      ),
    );
  }
}

/// What is paid and left, under the perforation.
class _Stub extends StatelessWidget {
  const new({
    required this.statement,
    required this.colors,
    required this.missing,
  });

  final Statement statement;
  final ReceiptColors colors;
  final int missing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = colors;
    final s = statement;
    final money = MoneyFormat(l10n.localeName);
    final dates = DateFormat.yMMMd(l10n.localeName);
    final state = s.paymentState;
    final body = theme.textTheme.bodySmall?.copyWith(color: c.muted);
    final note = switch (s) {
      _ when missing > 0 => l10n.statementLinesMissing(missing),
      Statement(paidAt: final at?) => l10n.statementLastPayment(
        dates.format(at),
      ),
      Statement(closedAt: final at?) => l10n.statementClosedOn(
        dates.format(at.toLocal()),
      ),
      _ => null,
    };
    final balance = switch (state) {
      PaymentState.unpaid || PaymentState.underpaid => l10n.statementLeftToPay(
        money.format(s.balance),
      ),
      PaymentState.overpaid => l10n.statementOverpaidBy(
        money.format(-s.balance),
      ),
      _ => null,
    };
    final pill = switch (state) {
      null => null,
      PaymentState.unpaid ||
      PaymentState.underpaid => l10n.billStubLeft(money.format(s.balance)),
      _ => l10n.billStubSettled,
    };
    return Container(
      color: c.paper,
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state != null) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.billStubPaid.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.muted,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      AmountText(
                        money.format(s.paidTotal),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: c.ink,
                          fontWeight: FontWeight.w300,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                if (pill != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorSchemes.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      pill,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: const Color(0xFF111111),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            PaymentBar(
              s,
              key: const Key('statement.paymentBar'),
              height: 6,
              track: c.ink.withValues(alpha: 0.14),
              paidColor: AppColorSchemes.accent,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.statementPaidOf(
                money.format(s.paidTotal),
                money.format(s.total),
              ),
              key: const Key('statement.paidOf'),
              style: body,
            ),
            if (balance != null)
              Text(
                balance,
                key: const Key('statement.balance'),
                style: body?.copyWith(
                  color: state == PaymentState.overpaid ? c.ink : c.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
          if (note != null)
            Padding(
              padding: EdgeInsets.only(top: state == null ? 0 : 2),
              child: Text(
                note,
                style: missing > 0 ? body?.copyWith(color: c.error) : body,
              ),
            ),
          if (state == null && note == null)
            Text(l10n.statementAdjustHint, style: body),
        ],
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const new(
    this.color, {
    required this.dash,
    required this.gap,
    this.width = 1,
  });

  final Color color;
  final double dash;
  final double gap;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = width > 1 ? StrokeCap.round : StrokeCap.butt;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dash).clamp(0, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}

/// Fine saw teeth of the torn bottom edge.
class _TeethPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 6.0;
    final path = Path()..moveTo(0, 0);
    for (var x = 0.0; x < size.width; x += step) {
      path
        ..lineTo(x + step / 2, size.height)
        ..lineTo((x + step).clamp(0, size.width), 0);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TeethPainter oldDelegate) => oldDelegate.color != color;
}
