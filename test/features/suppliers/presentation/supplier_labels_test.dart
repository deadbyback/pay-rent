import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';
import 'package:pay_rent/features/suppliers/presentation/supplier_labels.dart';

void main() {
  String target(ChannelKind kind, String uri) =>
      channelTarget(SupplierChannel(kind: kind, uri: Uri.parse(uri)));

  test('a channel shows the bot, the site or the number', () {
    expect(
      target(ChannelKind.telegram, 'https://t.me/oeifuabot'),
      '@oeifuabot',
    );
    expect(
      target(ChannelKind.viber, 'viber://pa?chatURI=pltoblenergobot'),
      '@pltoblenergobot',
    );
    expect(
      target(ChannelKind.viber, 'viber://pa/info?uri=zakarpatenergybot'),
      '@zakarpatenergybot',
    );
    expect(target(ChannelKind.viber, 'viber://forward'), 'Viber');
    expect(
      target(ChannelKind.cabinet, 'https://www.energy.cv.ua/'),
      'energy.cv.ua',
    );
    expect(target(ChannelKind.phone, 'tel:0800309595'), '0800309595');
  });
}
