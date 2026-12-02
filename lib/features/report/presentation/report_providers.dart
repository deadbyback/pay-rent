import 'package:pay_rent/features/report/domain/report.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'report_providers.g.dart';

/// The report over the last [months] months up to the current one, or
/// over every month with [months] 0.
@riverpod
Future<Report> report(Ref ref, int months) async {
  final periods = await ref.watch(billingPeriodsProvider.future);
  final shown = months <= 0 ? periods : periods.take(months).toList();
  final statements = <Statement>[];
  for (final period in shown.reversed) {
    final statement = await ref.watch(statementProvider(period.key).future);
    if (statement != null) statements.add(statement);
  }
  return buildReport(statements);
}
