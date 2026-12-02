import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/export/data/message_options_store.dart';
import 'package:pay_rent/features/export/data/share_service.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late Directory exports;
  late FakeShareService share;

  setUp(() async {
    db = createTestDatabase();
    exports = Directory.systemTemp.createTempSync('exports');
    share = FakeShareService();
    final ids = SequentialIdGenerator();
    final clock = FakeClock(testNow);
    final property = await DriftPropertyRepository(db, ids, clock).create(
      const PropertyDraft(
        name: 'Flat',
        role: PropertyRole.tenant,
        address: '1 Khreshchatyk St',
      ),
    );
    final water = await DriftMeterRepository(db, ids, clock).create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: MeterType.coldWater,
        installedAt: DateTime.utc(2026, 8),
        initialValue: Decimal.parse('100'),
      ),
    );
    await DriftReadingRepository(db, ids, clock).create(
      ReadingDraft(
        meterId: water.id,
        takenAt: DateTime.utc(2026, 11, 28),
        value: Decimal.parse('103.5'),
      ),
    );
    final charges = DriftChargeRepository(db, ids, clock);
    await charges.create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.perUnit,
        title: 'Cold water',
        price: Decimal.parse('30.384'),
        validFrom: DateTime.utc(2026, 8),
        meterId: water.id,
      ),
    );
    await charges.create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.fixed,
        title: 'Rent',
        price: Decimal.parse('12000'),
        validFrom: DateTime.utc(2026, 8),
      ),
    );
  });

  tearDown(() async {
    await db.close();
    exports.deleteSync(recursive: true);
  });

  /// Lets the export's file and font work finish.
  Future<void> waitForShare(WidgetTester tester, int count) async {
    for (var i = 0; i < 50 && share.shared.length < count; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('previews a bill and shares it as PDF and image', (tester) async {
    final container = await tester.pumpApp(
      database: db,
      overrides: [
        shareServiceProvider.overrideWithValue(share),
        exportFilesProvider.overrideWithValue(ExportFiles(() async => exports)),
      ],
    );

    await tester.tapKey('month.openBill');
    await tester.tapKey('bill.export');

    expect(find.text('Send bill'), findsOneWidget);
    final preview = find.byKey(const Key('export.preview'));
    expect(
      find.descendant(of: preview, matching: find.text('Utility bill')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: preview, matching: find.text('₴12,106.34')),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: preview,
        matching: find.text('100 (Aug 1) → 103.5 (Nov 28)'),
      ),
      findsOneWidget,
    );
    expect(find.text('No photos this month'), findsOneWidget);

    // The document language is separate from the app's (FR-25).
    await tester.tapKey('export.language');
    await tester.tapAndSettle(find.text('Українська').last);
    expect(
      find.descendant(
        of: preview,
        matching: find.text('Рахунок за комунальні послуги'),
      ),
      findsOneWidget,
    );
    expect(find.text('Send bill'), findsOneWidget);
    expect(
      container.read(settingsRepositoryProvider).exportLanguage?.code,
      'uk',
    );

    await tester.tap(find.byKey(const Key('export.share')));
    await tester.pump();
    await waitForShare(tester, 1);
    final pdf = share.shared.single;
    expect(pdf.mimeType, 'application/pdf');
    expect(pdf.path, endsWith('bill-2026-11.pdf'));
    expect(pdf.subject, 'Рахунок за комунальні послуги · Листопад 2026');
    final pdfBytes = File(pdf.path).readAsBytesSync();
    expect(ascii.decode(pdfBytes.sublist(0, 5)), '%PDF-');
    if (Platform.environment['EXPORT_DUMP'] case final dump?) {
      File('$dump/bill.pdf').writeAsBytesSync(pdfBytes);
    }

    await tester.ensureVisible(find.text('Image'));
    await tester.tap(find.text('Image'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export.share')));
    await tester.pump();
    await waitForShare(tester, 2);
    final png = share.shared.last;
    expect(png.mimeType, 'image/png');
    expect(png.path, endsWith('bill-2026-11.png'));
    final pngBytes = File(png.path).readAsBytesSync();
    expect(pngBytes.sublist(1, 4), ascii.encode('PNG'));
    // 1200 px wide: bytes 16-19 of the IHDR chunk.
    expect(pngBytes.sublist(16, 20), [0, 0, 1200 ~/ 256, 1200 % 256]);
  });

  testWidgets('sends the bill as text and remembers what was left out', (
    tester,
  ) async {
    final container = await tester.pumpApp(
      database: db,
      overrides: [shareServiceProvider.overrideWithValue(share)],
    );

    await tester.tapKey('month.openBill');
    await tester.tapKey('bill.export');
    await tester.tapAndSettle(find.text('Text'));

    String preview() => tester
        .widget<SelectableText>(find.byKey(const Key('export.text.preview')))
        .data!;
    final full = preview();
    expect(full, startsWith('Flat · November 2026'));
    expect(full, contains('💧 Cold water — ₴106.34'));
    expect(full, contains('100 → 103.5 m³'));
    expect(full, contains('• Rent — ₴12,000.00'));
    expect(full, contains('Total: ₴12,106.34'));
    expect(full, endsWith('Calculated in Pay Rent'));

    await tester.tapAndSettle(find.text('Meter values (previous → current)'));
    await tester.tapAndSettle(find.widgetWithText(CheckboxListTile, 'Rent'));
    final short = preview();
    expect(short, isNot(contains('100 → 103.5')));
    expect(short, isNot(contains('• Rent')));
    expect(short, contains('Total: ₴106.34'));

    await tester.tapKey('export.share');
    expect(share.texts.single, short);

    // Next time the message comes out the same.
    final store = container.read(messageOptionsStoreProvider);
    final options = store.optionsFor(
      (await container.read(currentPropertyProvider.future))!.id,
    );
    expect(options.readings, isFalse);
    expect(options.hiddenCharges, hasLength(1));
  });
}
