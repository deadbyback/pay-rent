import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';

/// How much of a month's bill is known.
enum MonthData {
  /// Every line has an amount.
  complete,

  /// Some lines lack a reading, an area or a capacity: an estimate.
  partial,

  /// Nothing billed.
  empty,
}

/// One month of the report: its total and what each service cost.
class ReportMonth {
  const new({
    required this.period,
    required this.total,
    required this.services,
    required this.data,
  });

  final BillingPeriod period;
  final Money total;

  /// Amount by service (the line's title), in the bill's order.
  final Map<String, Money> services;
  final MonthData data;
}

/// A service's part of the period's spending.
class ServiceShare {
  const new({required this.service, required this.amount, required this.share});

  final String service;
  final Money amount;

  /// From 0 to 1.
  final double share;
}

/// Spending over a run of months: totals, the average month, the most
/// expensive one and what each service took.
class Report {
  const new({
    required this.months,
    required this.total,
    required this.average,
    required this.shares,
    this.serviceMeters = const {},
    this.maxMonth,
  });

  /// The meter behind each metered service, for its utility color.
  final Map<String, String> serviceMeters;

  /// Oldest first.
  final List<ReportMonth> months;

  final Money total;

  /// Average over the months that billed anything.
  final Money average;

  /// The month with the highest total; `null` when nothing was billed.
  final ReportMonth? maxMonth;

  /// Largest first.
  final List<ServiceShare> shares;

  /// Every service in the period, largest first, for a stable legend.
  List<String> get services => [for (final s in shares) s.service];
}

/// The report over [statements], one per month, oldest first.
Report buildReport(List<Statement> statements) {
  final months = [
    for (final s in statements)
      ReportMonth(
        period: s.period,
        total: s.total,
        services: _byService(s.lines),
        data: s.lines.isEmpty
            ? MonthData.empty
            : s.isComplete
            ? MonthData.complete
            : MonthData.partial,
      ),
  ];
  final billed = [
    for (final m in months)
      if (m.data != MonthData.empty) m,
  ];
  final total = Money.sum([for (final m in billed) m.total]);
  final byService = <String, Money>{};
  for (final m in billed) {
    for (final MapEntry(key: service, value: amount) in m.services.entries) {
      byService[service] = (byService[service] ?? Money.zero) + amount;
    }
  }
  final shares = [
    for (final MapEntry(key: service, value: amount) in byService.entries)
      ServiceShare(
        service: service,
        amount: amount,
        share: total.minor <= 0 ? 0 : amount.minor / total.minor,
      ),
  ]..sort((a, b) => b.amount.minor.compareTo(a.amount.minor));
  ReportMonth? maxMonth;
  for (final m in billed) {
    if (maxMonth == null || m.total > maxMonth.total) maxMonth = m;
  }
  return Report(
    months: months,
    total: total,
    average: billed.isEmpty
        ? Money.zero
        : Money.minor((total.minor / billed.length).round()),
    shares: shares,
    serviceMeters: {
      for (final st in statements)
        for (final line in st.lines) line.title: ?line.meterId,
    },
    maxMonth: maxMonth,
  );
}

/// Lines of the same title, like day and night electricity, add up.
Map<String, Money> _byService(List<StatementLine> lines) {
  final services = <String, Money>{};
  for (final line in lines) {
    if (line.total case final total?) {
      services[line.title] = (services[line.title] ?? Money.zero) + total;
    }
  }
  return services;
}
