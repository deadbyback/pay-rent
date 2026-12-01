/// Google Play screenshots, rendered without a device.
///
/// Skipped in normal test runs. To refresh the images in
/// `fastlane/metadata/android/<locale>/images/phoneScreenshots/`:
///
/// ```sh
/// flutter test --run-skipped --tags store-screenshots --update-goldens
/// ```
///
/// Every language gets the same scenes, filled with sample data in that
/// language. The images are 1080x1920, which Play accepts for phones.
@Tags(['store-screenshots'])
library;

import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_router.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../helpers/fakes.dart';
import '../helpers/interactions.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_database.dart';

/// 1080x1920 physical pixels on a common 411 dp wide phone.
const _pixelRatio = 2.625;
const _logicalSize = Size(1080 / _pixelRatio, 1920 / _pixelRatio);

/// Sample data written in each store language.
typedef _Texts = ({
  String place,
  String address,
  String rent,
  String coldWater,
  String hotWater,
  String electricityDay,
  String electricityNight,
  String gas,
  String heating,
  String internet,
});

const _languages = <String, (String, _Texts)>{
  'en-US': (
    'en',
    (
      place: 'Kyiv flat',
      address: '12 Khreshchatyk St, apt 34, Kyiv',
      rent: 'Rent',
      coldWater: 'Cold water',
      hotWater: 'Hot water',
      electricityDay: 'Electricity, day',
      electricityNight: 'Electricity, night',
      gas: 'Gas',
      heating: 'Heating',
      internet: 'Internet',
    ),
  ),
  'uk': (
    'uk',
    (
      place: 'Квартира в Києві',
      address: 'вул. Хрещатик, 12, кв. 34, Київ',
      rent: 'Оренда',
      coldWater: 'Холодна вода',
      hotWater: 'Гаряча вода',
      electricityDay: 'Електроенергія, день',
      electricityNight: 'Електроенергія, ніч',
      gas: 'Газ',
      heating: 'Опалення',
      internet: 'Інтернет',
    ),
  ),
  'ru-RU': (
    'ru',
    (
      place: 'Квартира в Киеве',
      address: 'ул. Крещатик, 12, кв. 34, Киев',
      rent: 'Аренда',
      coldWater: 'Холодная вода',
      hotWater: 'Горячая вода',
      electricityDay: 'Электричество, день',
      electricityNight: 'Электричество, ночь',
      gas: 'Газ',
      heating: 'Отопление',
      internet: 'Интернет',
    ),
  ),
};

Future<void> _loadFonts() async {
  Future<void> load(String family, String asset) async {
    final loader = FontLoader(family)..addFont(rootBundle.load(asset));
    await loader.load();
  }

  await load('RobotoFlex', 'assets/fonts/RobotoFlex.ttf');
  // Widgets that don't take the theme's font fall back to Roboto.
  await load('Roboto', 'assets/fonts/RobotoFlex.ttf');
  await load('RobotoMono', 'assets/fonts/RobotoMono.ttf');
  await load(
    'packages/material_symbols_icons/MaterialSymbolsRounded',
    'packages/material_symbols_icons/lib/fonts/MaterialSymbolsRounded.ttf',
  );
  await load(
    'packages/material_symbols_icons/MaterialSymbolsOutlined',
    'packages/material_symbols_icons/lib/fonts/MaterialSymbolsOutlined.ttf',
  );
  await load('MaterialIcons', 'fonts/MaterialIcons-Regular.otf');
}

/// A place with four meters, five months of readings and the usual
/// charges, so every screen has something to show.
Future<({Meter coldWater})> _seed(AppDatabase db, _Texts t) async {
  final ids = SequentialIdGenerator();
  final clock = FakeClock(testNow);
  final property = await DriftPropertyRepository(db, ids, clock).create(
    PropertyDraft(
      name: t.place,
      role: PropertyRole.tenant,
      address: t.address,
      areaM2: Decimal.parse('54.3'),
      residents: 2,
    ),
  );
  final meters = DriftMeterRepository(db, ids, clock);
  final readings = DriftReadingRepository(db, ids, clock);
  final charges = DriftChargeRepository(db, ids, clock);
  final since = DateTime.utc(2026, 6, 25);

  Future<Meter> meter(
    MeterType type,
    List<String> values, {
    List<String>? night,
  }) async {
    final created = await meters.create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: type,
        installedAt: since,
        initialValue: Decimal.parse(values.first),
      ).copyWith(
        scheme: night == null ? MeterScheme.single : MeterScheme.dayNight,
        initialValueNight: night == null ? null : Decimal.parse(night.first),
      ),
    );
    for (var i = 1; i < values.length; i++) {
      await readings.create(
        ReadingDraft(
          meterId: created.id,
          takenAt: DateTime.utc(2026, 6 + i, 25),
          value: Decimal.parse(values[i]),
          valueNight: night == null ? null : Decimal.parse(night[i]),
          source: i.isEven ? ReadingSource.ocr : ReadingSource.manual,
        ),
      );
    }
    return created;
  }

  final cold = await meter(MeterType.coldWater, [
    '1098.214',
    '1103.540',
    '1109.102',
    '1113.876',
    '1119.311',
    '1124.797',
  ]);
  final hot = await meter(MeterType.hotWater, [
    '412.030',
    '414.950',
    '417.812',
    '420.401',
    '423.388',
    '426.102',
  ]);
  final power = await meter(
    MeterType.electricity,
    // November's electricity and gas are not in yet, so the month shows
    // an estimate and what is left to read.
    ['18240', '18402', '18571', '18733', '18910'],
    night: ['9120', '9201', '9286', '9369', '9455'],
  );
  final gas = await meter(MeterType.gas, [
    '6301.120',
    '6309.004',
    '6316.510',
    '6324.870',
    '6338.450',
  ]);

  Future<void> charge(
    ChargeKind kind,
    String title,
    String price, {
    Meter? meter,
    TariffZone zone = TariffZone.any,
  }) => charges.create(
    ChargeDraft(
      propertyId: property.id,
      kind: kind,
      title: title,
      price: Decimal.parse(price),
      validFrom: since,
      meterId: meter?.id,
      zone: zone,
    ),
  );

  await charge(ChargeKind.fixed, t.rent, '15000');
  await charge(ChargeKind.perUnit, t.coldWater, '30.384', meter: cold);
  await charge(ChargeKind.perUnit, t.hotWater, '99.97', meter: hot);
  await charge(
    ChargeKind.perUnit,
    t.electricityDay,
    '4.32',
    meter: power,
    zone: TariffZone.day,
  );
  await charge(
    ChargeKind.perUnit,
    t.electricityNight,
    '2.16',
    meter: power,
    zone: TariffZone.night,
  );
  await charge(ChargeKind.perUnit, t.gas, '7.96', meter: gas);
  await charge(ChargeKind.perArea, t.heating, '31.2');
  await charge(ChargeKind.fixed, t.internet, '250');
  return (coldWater: cold);
}

void main() {
  setUpAll(_loadFonts);

  for (final MapEntry(key: locale, value: (code, texts))
      in _languages.entries) {
    testWidgets('store screenshots in $locale', (tester) async {
      // Touch mode: no keyboard focus rings on buttons.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      // Tests draw shadows as solid outlines unless told otherwise.
      debugDisableShadows = false;
      tester.view
        ..physicalSize = _logicalSize * _pixelRatio
        ..devicePixelRatio = _pixelRatio;
      addTearDown(tester.view.reset);

      final db = createTestDatabase();
      addTearDown(db.close);
      final seeded = await tester.runAsync(() => _seed(db, texts));

      final container = await tester.pumpApp(
        database: db,
        preferences: {SharedPrefsSettingsRepository.languageKey: code},
      );
      final router = container.read(appRouterProvider);

      final dir =
          '../../fastlane/metadata/android/$locale/images/phoneScreenshots';
      var shot = 0;
      Future<void> capture(String name) async {
        await tester.pumpAndSettle();
        shot++;
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$dir/${shot}_$name.png'),
        );
      }

      Future<void> open(String route) async {
        router.go(route);
        await tester.pumpAndSettle();
      }

      await capture('month');
      await open(AppRoutes.meterDetail(seeded!.coldWater.id));
      await capture('meter_history');

      // October: closed and partly paid.
      await open(AppRoutes.bill('2026-10'));
      await tester.tapKey('bill.close');
      await tester.tapKey('bill.close.confirm');
      await tester.tapKey('bill.addPayment');
      await tester.enterKey('bill.paid.amount', '15000');
      await tester.tapKey('bill.paid.save');
      await capture('bill');

      await open(AppRoutes.meters);
      await capture('meters');
      await open(AppRoutes.billExport('2026-10'));
      await capture('export');
      await open(AppRoutes.tariffs);
      await capture('tariffs');

      // The test framework checks that debug flags are back to normal.
      debugDisableShadows = true;
    });
  }

  tearDownAll(() {
    // Golden comparisons write failures next to the test; they are not
    // store images.
    final failures = Directory('test/store_screenshots/failures');
    if (failures.existsSync()) failures.deleteSync(recursive: true);
  });
}
