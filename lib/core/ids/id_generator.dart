import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'id_generator.g.dart';

/// Produces identifiers for new records.
///
/// Every table uses a client-generated UUID as its primary key, so records
/// can be created offline and merged on the server later without conflicts.
abstract interface class IdGenerator {
  String newId();
}

/// Time-ordered UUID v7: unique across devices and index-friendly.
class UuidV7IdGenerator implements IdGenerator {
  const new([this._uuid = const Uuid()]);

  final Uuid _uuid;

  @override
  String newId() => _uuid.v7();
}

@Riverpod(keepAlive: true)
IdGenerator idGenerator(Ref ref) => const UuidV7IdGenerator();
