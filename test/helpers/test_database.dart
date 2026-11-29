import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:pay_rent/core/db/app_database.dart';

/// A fresh in-memory database with the production schema.
AppDatabase createTestDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);
