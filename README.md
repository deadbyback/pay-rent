# Pay Rent

Mobile app (Flutter, Android first) for reading, storing and sharing utility meter readings and calculating the monthly budget for utilities and rent.

## Documentation (RU)

- [Техническое задание](docs/SPEC.md)
- [Архитектура](docs/ARCHITECTURE.md)
- [План разработки](docs/ROADMAP.md)
- [Дизайн](docs/DESIGN.md)

## Development

Requirements: Flutter 3.50 (stable), JDK 17, Android SDK.

```sh
flutter pub get
flutter run                      # on a connected device or emulator
```

Code generation (Drift, Riverpod, freezed). Generated files are committed;
CI fails if they are stale.

```sh
dart run build_runner watch      # or `build` once
```

Checks run by CI on every pull request:

```sh
dart format --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
flutter build apk --debug
```

### Localization

Strings live in `lib/l10n/arb/` (`app_en.arb` is the source). After editing,
`flutter pub get` or `flutter gen-l10n` regenerates `lib/l10n/gen/`.

### Database migrations

1. Change tables in `lib/core/db/tables/` and bump `schemaVersion` in
   `lib/core/db/app_database.dart`.
2. Run `dart run drift_dev make-migrations`: it saves the schema snapshot to
   `drift_schemas/`, generates the step-by-step migration helper and tests.
3. Write the migration step and run `flutter test`.
