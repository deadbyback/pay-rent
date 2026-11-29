import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/ids/id_generator.dart';

void main() {
  const generator = UuidV7IdGenerator();

  test('generates RFC 9562 version 7 UUIDs', () {
    final id = generator.newId();

    const hex = '[0-9a-f]';
    final uuidV7 = RegExp('^$hex{8}-$hex{4}-7$hex{3}-[89ab]$hex{3}-$hex{12}\$');
    expect(id, matches(uuidV7));
  });

  test('generates unique ids', () {
    final ids = [for (var i = 0; i < 1000; i++) generator.newId()];

    expect(ids.toSet(), hasLength(ids.length));
  });

  test('ids created later sort after earlier ones', () async {
    final earlier = generator.newId();
    await Future<void>.delayed(const Duration(milliseconds: 2));
    final later = generator.newId();

    expect(earlier.compareTo(later), lessThan(0));
  });
}
