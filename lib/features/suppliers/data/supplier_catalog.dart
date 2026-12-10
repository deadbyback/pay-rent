import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'supplier_catalog.g.dart';

/// The bundled directory of suppliers.
class SupplierCatalog {
  const new(this.suppliers);

  /// Parses the directory's JSON. Entries this app version cannot read
  /// (a new meter type or channel) are skipped, never fatal.
  factory parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final suppliers = <Supplier>[];
    for (final entry in json['suppliers'] as List<dynamic>) {
      final e = entry as Map<String, dynamic>;
      try {
        final window = e['window'] as Map<String, dynamic>;
        final supplier = Supplier(
          id: e['id'] as String,
          names: (e['names'] as Map<String, dynamic>).cast<String, String>(),
          meterTypes: {
            for (final t in e['meterTypes'] as List<dynamic>)
              MeterType.fromDbName(t as String),
          },
          window: SubmissionWindow(
            fromDay: window['from'] as int,
            toDay: window['to'] as int,
          ),
          channels: [
            for (final c in e['channels'] as List<dynamic>)
              SupplierChannel(
                kind: ChannelKind.fromName(
                  (c as Map<String, dynamic>)['kind'] as String,
                ),
                uri: Uri.parse(c['uri'] as String),
              ),
          ],
          regions: e['regions'] as String? ?? '',
          accountDigits: e['accountDigits'] as int?,
          coverage: switch (e['coverage']) {
            final Map<String, dynamic> c => SupplierCoverage.fromJson(c),
            _ => null,
          },
        );
        if (supplier.window.isValid && supplier.names.containsKey('uk')) {
          suppliers.add(supplier);
        }
      } on Object {
        continue;
      }
    }
    return SupplierCatalog(suppliers);
  }

  static const assetPath = 'assets/suppliers/ua.json';

  final List<Supplier> suppliers;

  Supplier? byId(String? id) =>
      id == null ? null : suppliers.where((s) => s.id == id).firstOrNull;

  /// Suppliers that take readings of [type]. With an [area], the ones
  /// that serve it come first, otherwise the directory's order is kept.
  List<Supplier> forType(MeterType type, {PropertyArea? area}) {
    final all = [
      for (final s in suppliers)
        if (s.meterTypes.contains(type)) s,
    ];
    if (area == null || area.isEmpty) return all;
    return [
      ...all.where((s) => s.serves(area)),
      ...all.where((s) => !s.serves(area)),
    ];
  }

  /// The usual window for [type] when the supplier is not in the
  /// directory.
  static SubmissionWindow defaultWindow(MeterType type) => switch (type) {
    MeterType.gas => const SubmissionWindow(fromDay: 1, toDay: 5),
    MeterType.electricity => const SubmissionWindow(fromDay: -2, toDay: 3),
    _ => const SubmissionWindow(fromDay: 1, toDay: 28),
  };
}

@Riverpod(keepAlive: true)
Future<SupplierCatalog> supplierCatalog(Ref ref) async {
  final pack = await ref.watch(regionPackProvider.future);
  if (!pack.hasSupplierDirectory) return const SupplierCatalog([]);
  return SupplierCatalog.parse(
    await rootBundle.loadString(SupplierCatalog.assetPath),
  );
}
