import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/properties/data/address_locator.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/found_address.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/properties/presentation/address_map_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

class FakeAddressLocator implements AddressLocator {
  LocateResult result = const Located(GeoPoint(50.4474, 30.5226));
  FoundAddress? found;
  final List<GeoPoint> asked = [];
  int located = 0;

  @override
  Future<LocateResult> locate() async {
    located++;
    return result;
  }

  @override
  Future<void> openSettings({required bool app}) async {}

  @override
  Future<FoundAddress?> addressAt(GeoPoint point) async {
    asked.add(point);
    return found;
  }
}

void main() {
  late AppDatabase db;
  late DriftPropertyRepository properties;

  setUp(() {
    db = createTestDatabase();
    properties = DriftPropertyRepository(
      db,
      SequentialIdGenerator(),
      FakeClock(testNow),
    );
  });

  tearDown(() => db.close());

  testWidgets('More opens the wizard while there is no place', (tester) async {
    await tester.pumpApp(database: db);
    await tester.tapAndSettle(find.text('More'));

    expect(find.text('Not set up yet'), findsOneWidget);
    await tester.tapKey('settings.property');
    expect(find.text('Step 1 of 2'), findsOneWidget);
  });

  testWidgets('edits the place from More', (tester) async {
    final property = await properties.create(
      PropertyDraft(
        name: 'Flat',
        role: PropertyRole.own,
        areaM2: Decimal.parse('54.3'),
      ),
    );
    await tester.pumpApp(database: db);
    await tester.tapAndSettle(find.text('More'));

    await tester.tapKey('settings.property');
    expect(find.text('54.3'), findsOneWidget);
    await tester.enterKey('property.name', 'Kyiv flat');
    await tester.enterKey('property.area', '0');
    await tester.tapKey('property.save');
    expect(find.text('Area must be more than 0'), findsOneWidget);

    await tester.enterKey('property.area', '61.5');
    await tester.enterKey('property.address', 'Khreshchatyk 1');
    await tester.tapKey('property.save');

    expect(find.text('Kyiv flat'), findsOneWidget);
    final saved = await properties.findById(property.id);
    expect(saved?.name, 'Kyiv flat');
    expect(saved?.areaM2, Decimal.parse('61.5'));
    expect(saved?.address, 'Khreshchatyk 1');
  });

  group('find on the map', () {
    late FakeAddressLocator locator;

    setUp(() => locator = FakeAddressLocator());

    Future<Property> openEditor(WidgetTester tester) async {
      final property = await properties.create(
        const PropertyDraft(name: 'Flat', role: PropertyRole.tenant),
      );
      await tester.pumpApp(
        database: db,
        overrides: [
          addressLocatorProvider.overrideWithValue(locator),
          addressMapTilesProvider.overrideWithValue(const SizedBox.shrink()),
        ],
      );
      await tester.tapAndSettle(find.text('More'));
      await tester.tapKey('settings.property');
      return property;
    }

    testWidgets('fills the address and region from the pin', (tester) async {
      locator.found = const FoundAddress(
        street: 'вулиця Хрещатик',
        house: '22',
        city: 'Київ',
        region: UaRegion.kyivCity,
      );
      final property = await openEditor(tester);

      await tester.tapKey('property.findAddress');
      expect(locator.located, 1);
      await tester.tapKey('addressMap.confirm');

      // The map opened at the phone's position, so the pin is there.
      final point = locator.asked.single;
      expect(point.latitude, closeTo(50.4474, 1e-6));
      expect(point.longitude, closeTo(30.5226, 1e-6));
      expect(find.text('вулиця Хрещатик, 22, Київ'), findsOneWidget);
      expect(find.text('Kyiv'), findsOneWidget);
      expect(
        find.text(
          'Address filled in. Add the apartment number if there is one.',
        ),
        findsOneWidget,
      );

      await tester.tapKey('property.save');
      final saved = await properties.findById(property.id);
      expect(saved?.address, 'вулиця Хрещатик, 22, Київ');
      expect(saved?.region, UaRegion.kyivCity);
      expect(saved?.city, 'Київ');
    });

    testWidgets('without location the map still works by hand', (tester) async {
      locator.result = const NotLocated(LocateFailure.denied);
      await openEditor(tester);

      await tester.tapKey('property.findAddress');
      expect(
        find.text('No access to location. You can still move the map by hand.'),
        findsOneWidget,
      );
      await tester.tapKey('addressMap.confirm');
      expect(locator.asked, hasLength(1));
      expect(
        find.text(
          "Couldn't find an address here. Check the internet or type it in.",
        ),
        findsOneWidget,
      );
    });

    testWidgets('the region can be picked by hand', (tester) async {
      final property = await openEditor(tester);
      await tester.tapKey('property.region');
      await tester.tapAndSettle(find.text('Cherkasy Oblast').last);
      await tester.tapKey('property.save');

      final saved = await properties.findById(property.id);
      expect(saved?.region, UaRegion.cherkasy);
      expect(saved?.city, isNull);
    });
  });
}
