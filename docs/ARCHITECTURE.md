# Pay Rent — Архитектура

Версия: 0.2 · Дата: 2026-11-29 · Уточнено по итогам этапа 0

## 1. Обзор

Local-first мобильное приложение на Flutter. На этапах 1–2 все данные живут на устройстве (SQLite). На этапе 3 добавляется сервер на Go с PostgreSQL для синхронизации и режима арендодателя; клиент при этом не переписывается, а получает дополнительную реализацию синхронизации за теми же репозиториями.

```
┌──────────────────────── Android-устройство ────────────────────────┐
│  UI (Flutter widgets)                                              │
│     │                                                              │
│  State / DI (Riverpod)                                             │
│     │                                                              │
│  Domain: сущности, use cases, калькулятор сметы (чистый Dart)       │
│     │                                                              │
│  Data: репозитории ── Drift (SQLite) ── файлы фото                  │
│                   └── [этап 3] SyncService ──┐                     │
│  Сервисы: Camera, OCR (ML Kit), PDF, Notifications                 │
└──────────────────────────────────────────────┼─────────────────────┘
                                               │ HTTPS (этап 3)
                              ┌────────────────▼────────────────┐
                              │ Go API ── PostgreSQL            │
                              │       └── S3-хранилище (фото)   │
                              └─────────────────────────────────┘
```

## 2. Стек клиента

| Задача | Решение |
|---|---|
| Фреймворк | Flutter 3.50 (stable), Dart 3.14; виджеты Material из пакета `material_ui` (замена `package:flutter/material.dart`) |
| Состояние и DI | Riverpod (riverpod_generator) |
| Навигация | go_router |
| Локальная БД | Drift (SQLite), миграции через schema versions |
| Модели | freezed + json_serializable |
| OCR | google_mlkit_text_recognition (на устройстве); позже своя TFLite-модель |
| Камера | camera |
| PDF | pdf (шрифт Roboto Flex: статические Regular и Bold в `assets/fonts/export/`) |
| Изображение сметы | рендер виджета в PNG (RepaintBoundary) |
| Уведомления | flutter_local_notifications + timezone |
| Поделиться | share_plus |
| Локализация | flutter_localizations + ARB (en, uk, ru) |
| ID | uuid (v7) |
| Тесты | flutter_test, mocktail, drift in-memory |
| Линт | very_good_analysis (без `public_member_api_docs`), `flutter analyze --fatal-infos` в CI |
| Настройки устройства | shared_preferences (`SharedPreferencesWithCache`): язык, тема |
| Иконки | material_symbols_icons (Rounded) |

## 3. Структура проекта

Структура по фичам, внутри каждой — слои.

```
lib/
  main.dart            # только вызов bootstrap()
  app/                 # bootstrap, PayRentApp, роутер, оболочка с NavigationBar, тема
  core/
    db/                # Drift: app_database.dart, tables/, миграции
    money/             # Money (копейки), MoneyFormat
    ids/               # IdGenerator (UUID v7)
    time/              # Clock (внедряемое время, UTC)
    preferences/       # SharedPreferences-провайдер
    widgets/           # общие виджеты (EmptyState)
    files/             # [этап 1] хранение фото, хеширование
    notifications/     # [этап 1]
  features/
    properties/
      domain/          # сущности (freezed), интерфейсы репозиториев; чистый Dart
      data/            # реализации на Drift, мапперы row ↔ entity, провайдеры
      presentation/    # экраны, виджеты, провайдеры состояния
    meters/
    month/             # вкладка Month
    bills/             # вкладка Bills
    settings/          # вкладка More: язык, тема
    readings/ tariffs/ statements/ export/ reminders/ backup/ ocr/   # ocr — этап 2
  l10n/
    arb/               # app_en.arb (источник), app_uk.arb, app_ru.arb
    gen/               # сгенерированный AppLocalizations
test/                  # зеркалит lib/; helpers/ с фейками и in-memory БД
drift_schemas/         # снимки схемы БД по версиям для тестов миграций
```

Правила зависимостей: `presentation → domain ← data`. Domain не импортирует Flutter и Drift. Фичи общаются через domain-интерфейсы.

Соглашения каркаса (этап 0):
- **DI через Riverpod с кодогенерацией** (`@riverpod`). Репозитории — `keepAlive`-провайдеры, возвращающие интерфейс; в тестах подменяются через `overrides`.
- **Таблицы Drift хранят enum как TEXT** со стабильным именем (`cold_water`), маппинг в enum домена — в `data/*_mapper.dart`. Таблицы не зависят от домена.
- **Время** берётся только из `Clock` (UTC), id — из `IdGenerator`; так репозитории детерминированно тестируются.
- **Даты в SQLite — ISO-8601 TEXT** (`store_date_time_values_as_text`), с миллисекундами — удобно для курсора синхронизации.
- **Сгенерированный код коммитится** (`*.g.dart`, `*.freezed.dart`, `lib/l10n/gen/`); CI перегенерирует и падает, если есть расхождение.
- **Миграции**: `dart run drift_dev make-migrations` сохраняет снимок схемы в `drift_schemas/` и генерирует тесты переходов между версиями.

## 4. Модель данных

Все таблицы содержат: `id` (UUID v7, TEXT PK), `created_at`, `updated_at`, `deleted_at` (soft delete). Это задел под синхронизацию.

```
Property        id, name, address, area_m2, residents, role(own|tenant|landlord), currency
Meter           id, property_id, type(cold_water|hot_water|electricity|gas|heat),
                unit, serial, digits, fraction_digits, installed_at, initial_value,
                initial_value_night?, replaced_by_id
MeterScheme     id, meter_id, scheme(single|day_night), valid_from      -- смена схемы электроэнергии;
                первая запись действует с установки, setScheme(дата) заменяет всё начиная с даты
Reading         id, meter_id, taken_at(день, одно показание в день), value, value_night?,
                source(manual|ocr|ocr_edited),
                photo_id?, note
Photo           id, path, sha256, taken_at                         -- path относительно каталога фото
Charge          id, property_id, kind(per_unit|per_area|fixed|per_person),
                meter_id?, zone(day|night|any), title, active_months(bitmask)
TariffRate      id, charge_id, price, valid_from                        -- история цен; price — Decimal TEXT
Statement       id, property_id, period(YYYY-MM), status(draft|closed|paid),
                total_minor, closed_at, paid_at, paid_minor
StatementLine   id, statement_id, charge_id, position, title, kind, unit, meter_id?,
                quantity?, unit_price?, amount_minor?, prev_value?, curr_value?,
                prev_reading_id?, curr_reading_id?, adjustment_minor, comment?
                -- в черновике хранится только корректировка, при закрытии — полный снимок
Reminder        id, property_id, type(readings|payment), day_of_month(1–28), time_minutes, enabled
```

Ключевые решения:
- **Деньги** — `int` в копейках (`*_minor`). Расход — `Decimal` (пакет `decimal`), хранится как TEXT.
- **Цена тарифа** — `Decimal` (TEXT, до 4 знаков): тарифы бывают точнее копейки (вода 30,384 ₴/м³). Округление до копеек — один раз, при умножении на количество в строке сметы.
- **Тарифы версионируются** через `valid_from`; при расчёте берётся тариф, действующий на конец периода (правило настраиваемое позже).
- **Закрытая смета — снимок**: `StatementLine` хранит копию названия, цены и количества, поэтому изменение тарифов не меняет историю.
- **Фото** — файлы в каталоге приложения, в БД путь и SHA-256 для доказательности.

## 5. Расчёт сметы

`calculateStatement` — чистая функция в domain (`features/statements/domain`):

```
input:  property, period, meters, readings by meter, charges, adjustments
output: List<StatementLine>
```

1. Черновик не хранится: он считается заново при каждом изменении показаний и тарифов. Строка `statements` появляется, когда у месяца есть корректировка или он закрыт.
2. Расход по начислению за единицу — сумма расхода показаний, снятых в этом месяце, от предыдущего показания (или начального значения счётчика). Нет показания в месяце — строка без суммы, месяц нельзя закрыть.
3. Замена счётчика: начисление указывает на новый счётчик, к расходу добавляется последний расход старого. В прошлых месяцах считается счётчик, который тогда работал.
4. День/ночь — по зонам, `any` — сумма зон.
5. Тариф — действующий на последний день месяца; начисление, у которого первая цена начинается позже, в месяц не входит. Сезонность — `active_months`.
6. per_area × площадь, per_person × жильцы, fixed × 1.
7. Сумма строки округляется до копейки один раз (половина — от нуля), итог — сумма строк с корректировками.

Покрывается unit-тестами с табличными кейсами.

**Экспорт (FR-22 – FR-25).** `buildBillDocument` собирает из сметы строки показаний (предыдущее → текущее, расход) и фото с временем съёмки и SHA-256. PDF строится пакетом `pdf`: первая страница — начисления, оплата и показания, дальше фото по два на строку в исходном размере. Картинка — тот же документ виджетом `BillImage`, снятым через `RepaintBoundary` шириной 1200 px, с миниатюрами фото. Экспорт всегда в светлой палитре; язык документа выбирается отдельно и запоминается (`settings.export_language`). Файл пишется во временную папку `exports/` и уходит в системное «Поделиться» (`share_plus`).

**Бэкап (FR-29).** `BackupService` пишет zip: `manifest.json` (формат, версия схемы, дата, счётчики), `pay_rent.sqlite` — снимок через `VACUUM INTO`, и `photos/` без повторного сжатия. Восстановление: архив распаковывается во временную папку, копия БД открывается как `AppDatabase` (миграции доводят старую схему до текущей), и только потом все таблицы копируются в живую БД одной транзакцией через `ATTACH`. Экраны обновляются сами, перезапуск не нужен. Затем заменяется папка фото. Копию из более новой версии приложения не принимаем.

## 6. OCR-конвейер (этап 2)

```
Камера с рамкой → кроп по рамке → предобработка (grayscale, контраст)
 → ML Kit Text Recognition → фильтр цифр, выбор наиболее вероятной строки
 → эвристики (число знаков, не меньше прошлого, разумный расход)
 → экран подтверждения (значение редактируемо) → Reading(source=ocr|ocr_edited)
```

Как устроено (этап 2, ч.1):
- `ScanScreen` (пакет `camera`): превью на весь экран, рамка 3:1 чуть выше середины, фонарик. Снимок уменьшается для хранения (`shrinkPhoto`, до 2048 px), а распознаётся оригинал. `ViewFrame` переводит рамку из координат экрана в доли фото с учётом обрезки превью (cover).
- `prepareForOcr` (в изоляте, пакет `image`): поворот по EXIF, кроп по рамке с запасом 8%, масштаб до 900–1600 px по ширине; две версии — цветной кроп и серый с растянутым контрастом. Фото из галереи идёт целиком.
- `MlKitMeterTextRecognizer` прогоняет обе версии через ML Kit (латиница, на устройстве) и отдаёт строки и слова с рамками (`OcrResult`).
- `pickReadingCandidates` (domain, чистая функция): похожие буквы → цифры (O→0, l→1, S→5, B→8), слова одной строки склеиваются (чёрные и красные барабаны), кандидат оценивается по раскладке барабанов счётчика (digits + fractionDigits), размеру и центру, правдоподобию (не меньше прошлого, близко к обычному расходу) и совпадению между версиями. Уверенный лучший кандидат подставляется в поле, остальные — чипами под ним.
- Источник показания: `ocr`, если сохранено как распознано, `ocr_edited`, если поправлено.
- Релиз: R8-правила для неиспользуемых моделей ML Kit, разрешение микрофона от плагина камеры убрано, камера не обязательна для установки.

Риски: 7-сегментные табло электросчётчиков и красные дробные барабаны. План: собрать датасет из подтверждённых фото (с согласия пользователя), затем дообучить TFLite-модель (детекция табло + распознавание цифр).

## 7. Уведомления

Планирование через `flutter_local_notifications` с `zonedSchedule`, пересоздание расписания при старте приложения и после перезагрузки (receiver BOOT_COMPLETED). Для Android 13+ — запрос POST_NOTIFICATIONS; точные будильники только при необходимости.

Как устроено (этап 1, ч.5):
- `planReminders` (domain, чистая функция) строит план на 62 дня вперёд по настройкам, показаниям и сметам: «пора снять показания» в выбранный день, «не хватает показания» в последний день месяца, «счёт за месяц» за 2 дня до срока и в день срока, «просрочен» один раз на следующий день. Тихие часы 22:00–8:00, не больше одного уведомления в день: напоминания одного дня объединяются, впереди самое важное.
- `ReminderSync` (в `MaterialApp.builder`) пересобирает план при каждом изменении данных или языка и заменяет все запланированные уведомления. Тексты уведомлений на языке приложения.
- Нажатие на уведомление открывает нужный экран (payload — маршрут go_router).
- Будильники неточные (`inexactAllowWhileIdle`): для ежемесячных напоминаний хватает, а разрешение на точные будильники не нужно.

## 8. Синхронизация и бэкенд (этап 3)

- **Сервер**: Go (chi или echo), PostgreSQL, sqlc для запросов, миграции через goose, хранение фото в S3-совместимом хранилище (MinIO локально).
- **Аутентификация**: email + одноразовый код или OAuth (Google), JWT access + refresh.
- **Протокол**: push/pull изменений по `updated_at` и курсору; конфликт — last-write-wins на уровне записи, для показаний — без конфликтов (append-only).
- **Режим арендодателя**: таблица `PropertyMember(property_id, user_id, role)`, приглашение по коду; арендатор публикует закрытые сметы, арендодатель видит их и отмечает оплату.

## 9. Качество и CI

- GitHub Actions: `flutter analyze`, `dart format --set-exit-if-changed`, `flutter test`, сборка debug APK на каждый PR.
- Релизные сборки — подписанный AAB, позже публикация в Google Play (internal testing).
- iOS — сборка в облаке (Codemagic или GitHub Actions macOS), когда дойдём.

## 10. Архитектурные решения (ADR, кратко)

| # | Решение | Альтернативы | Причина |
|---|---|---|---|
| 1 | Flutter | KMP, React Native | Опыт Dart, одна кодовая база, готовые плагины |
| 2 | Local-first, SQLite/Drift | Сразу облако | MVP для себя, офлайн, без затрат на сервер |
| 3 | Riverpod | Bloc | Меньше шаблонного кода, удобный DI и тестирование |
| 4 | UUID v7 + soft delete с первого дня | Автоинкремент | Безболезненная синхронизация позже |
| 5 | ML Kit на устройстве | Облачный OCR | Офлайн, бесплатно, приватно |
| 6 | Go + PostgreSQL для бэкенда | PHP/Yii, Rust | Производительность и простота деплоя; Rust не окупается для CRUD |
