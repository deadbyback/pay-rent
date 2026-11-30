import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/data/photo_picker.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/replace_meter.dart';
import 'package:pay_rent/features/suppliers/data/submit_actions.dart';
import 'package:pay_rent/features/suppliers/data/supplier_catalog.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/data/tariff_catalog.dart';

import '../../../helpers/fake_photos.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

class FakeSubmitActions implements SubmitActions {
  final copied = <String>[];
  final opened = <Uri>[];
  bool canOpen = true;

  @override
  Future<void> copy(String text) async => copied.add(text);

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return canOpen;
  }
}

void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late FakeClock clock;
  late DriftMeterRepository meters;
  late DriftReadingRepository readings;
  late Property property;
  late FakeSubmitActions actions;
  late FakePhotoPicker picker;

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    clock = FakeClock(testNow);
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    meters = DriftMeterRepository(db, ids, clock);
    readings = DriftReadingRepository(db, ids, clock);
    actions = FakeSubmitActions();
    picker = FakePhotoPicker()..path = '/tmp/reply.png';
  });

  tearDown(() => db.close());

  Future<List<SubmissionRow>> liveSubmissions() =>
      (db.select(db.submissions)..where((s) => s.deletedAt.isNull())).get();

  Future<Meter> addGasMeter() async {
    final meter = await meters.create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: MeterType.gas,
        installedAt: DateTime.utc(2026, 8),
        initialValue: Decimal.parse('6000'),
      ),
    );
    await readings.create(
      ReadingDraft(
        meterId: meter.id,
        takenAt: DateTime.utc(2026, 11, 28),
        value: Decimal.parse('6357.481'),
      ),
    );
    return meter;
  }

  Future<void> openMeter(
    WidgetTester tester,
    Meter meter, {
    TariffCatalog tariffs = TariffCatalog.empty,
  }) async {
    await tester.pumpApp(
      database: db,
      tariffs: tariffs,
      overrides: [
        submitActionsProvider.overrideWithValue(actions),
        // The bundle loads assets with real I/O, which widget tests
        // don't wait for.
        supplierCatalogProvider.overrideWithValue(
          AsyncData(
            SupplierCatalog.parse(
              File(SupplierCatalog.assetPath).readAsStringSync(),
            ),
          ),
        ),
        photoPickerProvider.overrideWithValue(picker),
        photoRepositoryProvider.overrideWithValue(FakePhotoRepository(db)),
      ],
    );
    await tester.tapAndSettle(find.text('Meters'));
    await tester.tapKey('meters.tile.${meter.id}');
  }

  testWidgets('sets up the supplier, sends the reading and keeps proof', (
    tester,
  ) async {
    final meter = await addGasMeter();
    await openMeter(tester, meter);

    await tester.tapKey('supplier.setUp');
    // Gas has one network operator in the directory: it is preselected.
    expect(find.text('Gas Networks of Ukraine'), findsOneWidget);
    expect(find.text('Accepted from day 1 to day 5'), findsOneWidget);
    await tester.enterKey('supplier.account', '0123456789');
    await tester.tapKey('supplier.save');

    final saved = (await meters.findById(meter.id))!.supplier!;
    expect(saved.supplierId, 'gas.grmu');
    expect(saved.account, '0123456789');
    expect(find.text('Account 0123456789'), findsOneWidget);
    // November 29: the gas window opens on December 1.
    expect(find.text('Not sent. Next window opens Dec 1'), findsOneWidget);

    await tester.tapKey('supplier.send');
    expect(find.text('6357'), findsOneWidget);
    await tester.tapKey('submit.channel.0');
    expect(actions.copied, ['0123456789']);
    expect(actions.opened, [Uri.parse('https://t.me/mygrmu_bot')]);

    // Back from Telegram: the snack bar offers to mark it.
    await tester.tap(find.widgetWithText(SnackBarAction, 'Mark as sent'));
    await tester.pumpAndSettle();
    await tester.enterKey('mark.confirmation', 'No. 4815');
    await tester.tapKey('mark.screenshot');
    await tester.tapKey('mark.save');

    final sent = (await liveSubmissions()).toList();
    expect(sent.single.channel, ChannelKind.telegram.name);
    expect(sent.single.confirmation, 'No. 4815');
    expect(sent.single.photoId, 'photo-1');
    expect(find.text('Sent Nov 29'), findsOneWidget);
    expect(find.text('Telegram · No. 4815'), findsOneWidget);

    await tester.tapKey('supplier.unmark');
    await tester.tapKey('supplier.unmark.confirm');
    expect(await liveSubmissions(), isEmpty);
    expect(find.text('Not sent. Next window opens Dec 1'), findsOneWidget);
  });

  testWidgets('suppliers serving the address come first', (tester) async {
    await DriftPropertyRepository(db, ids, clock).update(
      property.copyWith(region: UaRegion.dnipropetrovsk, city: 'Дніпро'),
    );
    final meter = await meters.create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: MeterType.coldWater,
        installedAt: DateTime.utc(2026, 8),
        initialValue: Decimal.parse('100'),
      ),
    );
    await openMeter(tester, meter);

    await tester.tapKey('supplier.setUp');
    // Kyiv's water utility is first in the directory; Dnipro's is chosen.
    expect(find.text('Dniprovodokanal'), findsOneWidget);
    await tester.tapKey('supplier.id');
    expect(
      find.byKey(const Key('supplier.servesHere.water.dnipro')),
      findsWidgets,
    );
    expect(
      find.byKey(const Key('supplier.servesHere.water.kyiv')),
      findsNothing,
    );
  });

  testWidgets('without a region the form says how to get suggestions', (
    tester,
  ) async {
    final meter = await addGasMeter();
    await openMeter(tester, meter);
    await tester.tapKey('supplier.setUp');
    expect(
      find.text(
        "Set the region in your home's details to see your suppliers first.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('the tariff comes with the supplier', (tester) async {
    final meter = await addGasMeter();
    await openMeter(
      tester,
      meter,
      tariffs: TariffCatalog.parse(
        File(TariffCatalog.assetPath).readAsStringSync(),
      ),
    );
    await tester.tapKey('supplier.setUp');
    await tester.tapKey('supplier.save');

    expect(
      find.text('Tariff added from the directory: ₴7.96/m³'),
      findsOneWidget,
    );
    final charges = await DriftChargeRepository(
      db,
      ids,
      clock,
    ).findByProperty(property.id);
    expect(charges.single.meterId, meter.id);
    expect(charges.single.title, 'Gas');
    expect(charges.single.rates.single.price.toString(), '7.96');
  });

  testWidgets('a supplier of your own with a phone number', (tester) async {
    final meter = await addGasMeter();
    await openMeter(tester, meter);
    await tester.tapKey('supplier.setUp');

    await tester.tapKey('supplier.id');
    await tester.tapAndSettle(find.text('Other…').last);
    await tester.tapKey('supplier.save');
    expect(find.text("Enter the supplier's name"), findsOneWidget);

    await tester.enterKey('supplier.name', 'Kyivgaz');
    await tester.enterKey('supplier.link', 'call them');
    await tester.tapKey('supplier.save');
    expect(
      find.text('Enter a link like t.me/bot or a phone number'),
      findsOneWidget,
    );
    await tester.enterKey('supplier.link', '044 123 45 67');
    await tester.tapKey('supplier.save');

    expect(find.text('Kyivgaz'), findsOneWidget);
    await tester.tapKey('supplier.send');
    await tester.tapKey('submit.channel.0');
    // Nothing to paste on a phone call.
    expect(actions.copied, isEmpty);
    expect(actions.opened, [Uri.parse('tel:0441234567')]);
  });

  testWidgets('says so when the channel cannot be opened', (tester) async {
    final meter = await addGasMeter();
    actions.canOpen = false;
    await openMeter(tester, meter);
    await tester.tapKey('supplier.setUp');
    await tester.tapKey('supplier.save');

    await tester.tapKey('supplier.send');
    await tester.tapKey('submit.channel.0');
    // No account number: the reading is copied instead.
    expect(actions.copied, ['6357']);
    expect(
      find.text("Couldn't open it. Is the app installed?"),
      findsOneWidget,
    );
  });

  test('a replacement meter keeps the supplier', () async {
    const supplier = MeterSupplier(
      window: SubmissionWindow(fromDay: 1, toDay: 5),
      supplierId: 'gas.grmu',
      account: '0123456789',
    );
    final meter = await addGasMeter();
    await meters.update(meter.copyWith(supplier: supplier));
    final replace = ReplaceMeter(
      meters,
      readings,
      DriftChargeRepository(db, ids, clock),
      DriftTransactionRunner(db),
    );
    final replacement = await replace(
      (await meters.findById(meter.id))!,
      replacedAt: DateTime.utc(2026, 11, 29),
      initialValue: Decimal.zero,
    );
    expect((await meters.findById(replacement.id))!.supplier, supplier);
  });
}
