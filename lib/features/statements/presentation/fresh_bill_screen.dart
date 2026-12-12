import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/money/money_input.dart';
import 'package:pay_rent/core/motion/state_switcher.dart';
import 'package:pay_rent/core/time/calendar_date.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/date_form_field.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/core/widgets/night/night_button.dart';
import 'package:pay_rent/core/widgets/skeleton.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/statements/data/drift_statement_repository.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/features/statements/presentation/widgets/bill_change_card.dart';
import 'package:pay_rent/features/statements/presentation/widgets/receipt.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// A month's bill: its lines, adjustments, closing and payment.
class FreshBillScreen extends ConsumerStatefulWidget {
  const new({required this.periodKey, this.openPayment = false, super.key});

  final String periodKey;

  /// Opens the payment dialog once the bill loads, if it waits for one
  /// (the "Mark as paid" button of a payment reminder).
  final bool openPayment;

  @override
  ConsumerState<FreshBillScreen> createState() => _FreshBillScreenState();
}

class _FreshBillScreenState extends ConsumerState<FreshBillScreen> {
  late bool _paymentPending = widget.openPayment;

  @override
  void initState() {
    super.initState();
    ref.read(designMetricsProvider).billOpened();
  }

  String get periodKey => widget.periodKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final statement = ref.watch(statementProvider(periodKey));
    if (_paymentPending && statement.hasValue) {
      _paymentPending = false;
      // A draft has to be closed first; its bar says so.
      if (statement.value case final s? when !s.isDraft && s.needsPayment) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_addPayment(context, ref, s));
        });
      }
    }
    final meters = {
      for (final m in ref.watch(allMetersProvider).value ?? const <Meter>[])
        m.id: m,
    };
    return StateSwitcher(
      state: statement.hasValue,
      child: switch (statement) {
        AsyncData(value: final s?) => Scaffold(
          appBar: AppBar(
            title: Text(l10n.periodName(s.period)),
            actions: [
              if (s.lines.isNotEmpty)
                IconButton(
                  key: const Key('bill.export'),
                  tooltip: l10n.exportTitle,
                  onPressed: () =>
                      context.push(AppRoutes.billExport(periodKey)),
                  icon: const Icon(Symbols.share_rounded),
                ),
            ],
          ),
          body: s.lines.isEmpty
              ? EmptyState(
                  icon: Symbols.receipt_long_rounded,
                  title: l10n.statementNoCharges,
                  message: l10n.statementNoChargesBody,
                  action: context.isNight
                      ? NightButton(
                          key: const Key('bill.setUpTariffs'),
                          label: l10n.tariffsTitle,
                          icon: Symbols.add_rounded,
                          onPressed: () => context.push(AppRoutes.tariffs),
                        )
                      : FilledButton.icon(
                          key: const Key('bill.setUpTariffs'),
                          onPressed: () => context.push(AppRoutes.tariffs),
                          icon: const Icon(Symbols.add_rounded),
                          label: Text(l10n.tariffsTitle),
                        ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    BillReceipt(
                      statement: s,
                      title: ref.watch(currentPropertyProvider).value?.name,
                      onTear: () =>
                          context.push(AppRoutes.billExport(periodKey)),
                      lines: [
                        for (final line in s.lines)
                          _LineTile(
                            statement: s,
                            line: line,
                            meter: meters[line.meterId],
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // The receipt of a draft already carries the hint.
                    if (!(context.isNight && s.isDraft && s.isComplete))
                      Text(
                        s.isDraft
                            ? l10n.statementAdjustHint
                            : l10n.billTearHint,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    if (ref.watch(billChangeProvider(periodKey)).value
                        case final change?) ...[
                      const SizedBox(height: 16),
                      BillChangeCard(change: change),
                    ],
                  ],
                ),
          bottomNavigationBar: s.lines.isEmpty ? null : _Actions(statement: s),
        ),
        AsyncError() => Scaffold(
          appBar: AppBar(),
          body: Center(child: Text(l10n.errorGeneric)),
        ),
        _ => Scaffold(
          appBar: AppBar(),
          body: const SkeletonList(header: true, itemCount: 4, itemHeight: 56),
        ),
      },
    );
  }
}

class _LineTile extends ConsumerWidget {
  const new({required this.statement, required this.line, this.meter});

  final Statement statement;
  final StatementLine line;
  final Meter? meter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = ReceiptColors.of(context);
    final money = MoneyFormat(l10n.localeName);
    final issue = line.issue;
    final detail = l10n.lineDetail(line);
    final fix = TextButton.styleFrom(
      foregroundColor: c.action,
      visualDensity: VisualDensity.compact,
    );
    return ReceiptLine(
      key: Key('bill.line.${line.chargeId}'),
      title: line.title,
      details: [
        if (issue != null)
          Text(l10n.lineIssueText(issue), style: TextStyle(color: c.error))
        else if (detail.isNotEmpty)
          Text(detail),
        if (line.isAdjusted)
          Text(
            [
              l10n.statementAdjustment(
                '${line.adjustment.isNegative ? '' : '+'}'
                '${money.format(line.adjustment)}',
              ),
              ?line.comment,
            ].join(' · '),
            key: Key('bill.line.${line.chargeId}.adjustment'),
          ),
      ],
      trailing: switch (issue) {
        LineIssue.missingReading when line.meterId != null => TextButton(
          key: Key('bill.line.${line.chargeId}.fix'),
          style: fix,
          onPressed: () => context.push(AppRoutes.readingNew(line.meterId!)),
          child: Text(l10n.statementEnterReading),
        ),
        LineIssue.missingArea => TextButton(
          key: Key('bill.line.${line.chargeId}.fix'),
          style: fix,
          onPressed: () => context.push(AppRoutes.property),
          child: Text(l10n.statementSetArea),
        ),
        LineIssue.missingCapacity => TextButton(
          key: Key('bill.line.${line.chargeId}.fix'),
          style: fix,
          onPressed: () => context.push(AppRoutes.chargeEdit(line.chargeId)),
          child: Text(l10n.statementSetCapacity),
        ),
        _ => Text(switch (line.total) {
          final total? => money.format(total),
          null => '—',
        }),
      },
      onTap: statement.isDraft && issue == null
          ? () => _adjust(context, ref)
          : null,
    );
  }

  Future<void> _adjust(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_AdjustmentResult>(
      context: context,
      builder: (context) => _AdjustmentDialog(line: line),
    );
    if (result == null) return;
    await ref
        .read(statementRepositoryProvider)
        .setAdjustment(
          propertyId: statement.propertyId,
          period: statement.period,
          line: line,
          amount: result.amount,
          comment: result.comment,
        );
  }
}

typedef _AdjustmentResult = ({Money amount, String? comment});

/// A manual correction of a line, such as a recalculation or a discount.
class _AdjustmentDialog extends StatefulWidget {
  const new({required this.line});

  final StatementLine line;

  @override
  State<_AdjustmentDialog> createState() => _AdjustmentDialogState();
}

class _AdjustmentDialogState extends State<_AdjustmentDialog> {
  late final _amount = TextEditingController(
    text: widget.line.adjustment.isZero
        ? ''
        : moneyInputText(widget.line.adjustment),
  );
  late final _comment = TextEditingController(text: widget.line.comment);
  var _submitted = false;

  @override
  void dispose() {
    _amount.dispose();
    _comment.dispose();
    super.dispose();
  }

  Money? get _parsed => _amount.text.trim().isEmpty
      ? Money.zero
      : parseMoneyInput(_amount.text, allowNegative: true);

  void _save() {
    final amount = _parsed;
    if (amount == null) {
      setState(() => _submitted = true);
      return;
    }
    Navigator.of(context).pop((amount: amount, comment: _comment.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final symbol = MoneyFormat(l10n.localeName).symbol;
    return AlertDialog(
      title: Text(l10n.statementAdjustTitle(widget.line.title)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('bill.adjust.amount'),
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: InputDecoration(
              labelText: l10n.statementAdjustAmount,
              helperText: l10n.statementAdjustAmountHelper,
              helperMaxLines: 2,
              suffixText: symbol,
              errorText: _submitted && _parsed == null
                  ? l10n.statementAmountInvalid
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('bill.adjust.comment'),
            controller: _comment,
            maxLength: 200,
            decoration: InputDecoration(
              labelText: l10n.statementAdjustComment,
              counterText: '',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('bill.adjust.save'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// Close month, add a payment, reopen: what the status allows.
class _Actions extends ConsumerWidget {
  const new({required this.statement});

  final Statement statement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final repository = ref.read(statementRepositoryProvider);
    final s = statement;
    final night = context.isNight;
    final addPayment = night
        ? NightButton(
            key: const Key('bill.addPayment'),
            label: l10n.statementAddPayment,
            icon: Symbols.payments_rounded,
            kind: s.needsPayment
                ? NightButtonKind.gradient
                : NightButtonKind.secondary,
            onPressed: () => _addPayment(context, ref, statement),
          )
        : s.needsPayment
        ? FilledButton.icon(
            key: const Key('bill.addPayment'),
            onPressed: () => _addPayment(context, ref, statement),
            icon: const Icon(Symbols.payments_rounded),
            label: Text(l10n.statementAddPayment),
          )
        : OutlinedButton.icon(
            key: const Key('bill.addPayment'),
            onPressed: () => _addPayment(context, ref, statement),
            icon: const Icon(Symbols.payments_rounded),
            label: Text(l10n.statementAddPayment),
          );
    final buttons = switch (s.status) {
      StatementStatus.draft => [
        Expanded(
          child: night
              ? NightButton(
                  key: const Key('bill.close'),
                  label: l10n.statementClose,
                  icon: Symbols.lock_rounded,
                  onPressed: s.isComplete ? () => _close(context, ref) : null,
                )
              : FilledButton.icon(
                  key: const Key('bill.close'),
                  onPressed: s.isComplete ? () => _close(context, ref) : null,
                  icon: const Icon(Symbols.lock_rounded),
                  label: Text(l10n.statementClose),
                ),
        ),
      ],
      _ when s.paidTotal.isZero => [
        TextButton(
          key: const Key('bill.reopen'),
          onPressed: () => repository.reopen(s.id!),
          child: Text(l10n.statementReopen),
        ),
        const SizedBox(width: 8),
        Expanded(child: addPayment),
      ],
      _ => [
        TextButton(
          key: const Key('bill.markUnpaid'),
          onPressed: () => repository.clearPayments(s.id!),
          child: Text(l10n.statementMarkUnpaid),
        ),
        const SizedBox(width: 8),
        Expanded(child: addPayment),
      ],
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (s.isDraft && !s.isComplete)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.statementCloseBlocked,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            Row(children: buttons),
          ],
        ),
      ),
    );
  }

  Future<void> _close(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          l10n.statementCloseTitle(l10n.periodName(statement.period)),
        ),
        content: Text(l10n.statementCloseBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('bill.close.confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.statementClose),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref
        .read(statementRepositoryProvider)
        .close(
          propertyId: statement.propertyId,
          period: statement.period,
          lines: statement.lines,
          closedAt: ref.read(clockProvider).now(),
        );
  }
}

/// Asks for a payment of [statement] and records it.
Future<void> _addPayment(
  BuildContext context,
  WidgetRef ref,
  Statement statement,
) async {
  final today = ref.read(clockProvider).now().toCalendarDate();
  final left = statement.balance;
  final result = await showDialog<({DateTime date, Money amount})>(
    context: context,
    builder: (context) => _PaymentDialog(
      amount: left > Money.zero ? left : statement.total,
      today: today,
    ),
  );
  if (result == null) return;
  await ref
      .read(statementRepositoryProvider)
      .addPayment(statement.id!, paidAt: result.date, amount: result.amount);
}

/// Asks when and how much was paid.
class _PaymentDialog extends StatefulWidget {
  const new({required this.amount, required this.today});

  /// Suggested amount: what is left to pay.
  final Money amount;
  final DateTime today;

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  late final _amount = TextEditingController(
    text: moneyInputText(widget.amount),
  );
  late DateTime _date = widget.today;
  var _submitted = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final amount = parseMoneyInput(_amount.text);
    if (amount == null || amount.isZero) {
      setState(() => _submitted = true);
      return;
    }
    Navigator.of(context).pop((date: _date, amount: amount));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.statementAddPayment),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DateFormField(
            key: const Key('bill.paid.date'),
            label: l10n.statementPaidDate,
            value: _date,
            firstDate: DateTime.utc(2000),
            lastDate: widget.today,
            onChanged: (date) => setState(() => _date = date),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('bill.paid.amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.statementPaidAmount,
              suffixText: MoneyFormat(l10n.localeName).symbol,
              errorText:
                  _submitted && (parseMoneyInput(_amount.text)?.isZero ?? true)
                  ? l10n.statementAmountInvalid
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('bill.paid.save'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
