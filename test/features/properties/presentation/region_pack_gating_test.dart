import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/region_pack.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';

void main() {
  Future<RegionPack> packOf(String? currency) async {
    final container = ProviderContainer(
      overrides: [
        currentPropertyProvider.overrideWith(
          (ref) => Stream.value(
            currency == null
                ? null
                : Property(
                    id: 'p',
                    name: 'Home',
                    role: PropertyRole.own,
                    currency: currency,
                  ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    // Listened to, so the autodisposed provider outlives the await.
    container.listen(regionPackProvider, (_, _) {});
    return await container.read(regionPackProvider.future);
  }

  test('the pack follows the currency of the property on screen', () async {
    expect(await packOf('UAH'), RegionPack.ua);
    expect(await packOf('PLN'), RegionPack.pl);
    expect(await packOf('EUR'), RegionPack.eu);
  });

  test('no place yet is Ukraine', () async {
    expect(await packOf(null), RegionPack.ua);
  });
}
