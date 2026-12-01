import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/suppliers/data/supplier_catalog.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';

void main() {
  group('the bundled directory', () {
    final catalog = SupplierCatalog.parse(
      File(SupplierCatalog.assetPath).readAsStringSync(),
    );

    test('reads every entry', () {
      expect(catalog.suppliers, hasLength(40));
      final ids = catalog.suppliers.map((s) => s.id).toSet();
      expect(ids, hasLength(catalog.suppliers.length));
    });

    test('every supplier has a reachable channel and a valid window', () {
      for (final s in catalog.suppliers) {
        expect(s.channels, isNotEmpty, reason: s.id);
        expect(s.window.isValid, isTrue, reason: s.id);
        for (final c in s.channels) {
          // Viber's own links open the bot in the app, as operators
          // publish them.
          final schemes = c.kind == ChannelKind.viber
              ? {'https', 'viber'}
              : {'https', 'tel'};
          expect(schemes, contains(c.uri.scheme), reason: s.id);
        }
        for (final language in ['uk', 'ru', 'en']) {
          expect(s.names[language], isNotNull, reason: '${s.id} $language');
        }
      }
    });

    test('gas goes to the network operator, from the 1st to the 5th', () {
      final gas = catalog.forType(MeterType.gas);
      expect(gas.map((s) => s.id), [
        'gas.grmu',
        'gas.kyivgaz',
        'gas.odesagaz',
        'gas.poltavagaz',
      ]);
      for (final s in gas) {
        expect(
          s.window,
          const SubmissionWindow(fromDay: 1, toDay: 5),
          reason: s.id,
        );
      }
      expect(
        gas.first.channels.first.uri,
        Uri.parse('https://t.me/mygrmu_bot'),
      );
    });

    test('skips entries it cannot read', () {
      final parsed = SupplierCatalog.parse('''
        {"suppliers": [
          {"id": "x", "names": {"uk": "X"}, "meterTypes": ["steam"],
           "window": {"from": 1, "to": 5}, "channels": []},
          {"id": "y", "names": {"uk": "Y"}, "meterTypes": ["gas"],
           "window": {"from": 1, "to": 5},
           "channels": [{"kind": "pigeon", "uri": "https://y.ua"}]}
        ]}
      ''');
      expect(parsed.suppliers.map((s) => s.id), ['y']);
      expect(parsed.suppliers.single.channels.single.kind, ChannelKind.other);
    });
  });

  group('a channel the user typed', () {
    test('a phone number', () {
      final c = SupplierChannel.custom('0 800 303-104')!;
      expect(c.kind, ChannelKind.phone);
      expect(c.uri.toString(), 'tel:0800303104');
    });

    test('a Telegram bot without a scheme', () {
      final c = SupplierChannel.custom('t.me/some_bot')!;
      expect(c.kind, ChannelKind.telegram);
      expect(c.uri.toString(), 'https://t.me/some_bot');
    });

    test('a web form', () {
      final c = SupplierChannel.custom('https://example.ua/meter')!;
      expect(c.kind, ChannelKind.other);
    });

    test('anything else is rejected', () {
      expect(SupplierChannel.custom(''), isNull);
      expect(SupplierChannel.custom('call me'), isNull);
      expect(SupplierChannel.custom('javascript:alert(1)'), isNull);
    });
  });

  test("a meter's channels: the directory's, then the user's", () {
    const supplier = MeterSupplier(
      window: SubmissionWindow(fromDay: 1, toDay: 5),
      link: '044 123 45 67',
    );
    final known = Supplier(
      id: 'k',
      names: const {'uk': 'K'},
      meterTypes: const {MeterType.gas},
      window: supplier.window,
      channels: [
        SupplierChannel(
          kind: ChannelKind.telegram,
          uri: Uri.parse('https://t.me/k_bot'),
        ),
      ],
      regions: '',
    );
    expect(supplier.channels(known).map((c) => c.kind), [
      ChannelKind.telegram,
      ChannelKind.phone,
    ]);
    expect(supplier.channels(null).map((c) => c.kind), [ChannelKind.phone]);
  });
}
