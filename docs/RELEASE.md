# PayRent — Релизные сборки и Google Play

Как собрать подписанную сборку и раздать её тестерам. Основной путь сейчас — APK из GitHub Releases, приложение само сообщает о новой версии. Google Play подключается без смены ключа (раздел 5 и `docs/PLAY.md`).

## Как устроена подпись

- Все сборки подписываются одним ключом `pay-rent-upload.jks`. Android ставит обновление поверх старой версии, только если подпись совпадает, поэтому **этот ключ нельзя терять**: без него тестерам придётся удалить приложение (вместе с данными, если не сделан бэкап) и ставить заново. Храни две копии ключа и пароля, например в менеджере паролей и на флешке.
- Ключ и пароли никогда не попадают в репозиторий. В CI они лежат в GitHub Secrets, локально — в `android/key.properties` (в `.gitignore`).
- Без ключа release-сборка подписывается отладочным ключом: `flutter run --release` работает, но такой файл Play не примет.

## 1. Создать ключ загрузки (один раз)

В PowerShell на своей машине. `keytool` идёт вместе с Android Studio, в папке `jbr\bin` (например `D:\Android Studio\jbr\bin`):

```powershell
mkdir E:\keys
& "D:\Android Studio\jbr\bin\keytool.exe" -genkeypair -v `
  -keystore E:\keys\pay-rent-upload.jks -storetype PKCS12 `
  -keyalg RSA -keysize 4096 -validity 10000 -alias upload
```

- Придумай длинный пароль. У хранилища PKCS12 пароль ключа совпадает с паролем хранилища.
- Имя/организацию можно заполнить как угодно, они не видны пользователям.
- Сохрани файл `.jks` и пароль в менеджере паролей. Папка `E:\keys` — вне репозитория.

## 2. Положить ключ в GitHub Secrets

Перевести файл в base64 и скопировать в буфер:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("E:\keys\pay-rent-upload.jks")) | Set-Clipboard
```

В репозитории: **Settings → Secrets and variables → Actions → New repository secret**. Создать четыре секрета:

| Секрет | Значение |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | содержимое буфера из команды выше |
| `ANDROID_KEYSTORE_PASSWORD` | пароль хранилища |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | тот же пароль |

Секреты не передаются в сборки из чужих форков, так что публичный репозиторий их не раскрывает.

### Отчёты о падениях и отзывы (Sentry)

1. Зарегистрироваться на [sentry.io](https://sentry.io), при создании организации выбрать регион данных **EU**.
2. Создать проект типа **Flutter**. Скопировать **DSN** (Project Settings → Client Keys).
3. В проекте: **Settings → Security & Privacy** включить **Prevent Storing of IP Addresses**; **Data Scrubber** оставить включённым.
4. Добавить секрет `SENTRY_DSN` с этим DSN.

Без секрета сборка ничего не отправляет: переключатель отчётов скрыт, отзыв уходит через меню «Поделиться». Отзывы видны в Sentry в разделе **User Feedback**, падения — в **Issues**. Что именно отправляется, описано в `docs/PRIVACY.md`.

Локальные сборки (`flutter run`, `flutter build apk` без флагов) тоже собираются без DSN и показывают номер сборки из `pubspec.yaml`, например «0.2.0 (1)»; у релиза из GitHub номер равен номеру запуска workflow. Чтобы локальная сборка отправляла отзывы, положить DSN в файл `dart_defines.json` в корне репозитория (он в `.gitignore`):

```json
{ "SENTRY_DSN": "https://...@....ingest.de.sentry.io/..." }
```

и запускать `flutter run --dart-define-from-file=dart_defines.json`. Такие отчёты приходят с окружением `debug`.

### Аккаунт и синхронизация (сервер)

Экран «Аккаунт и синхронизация» в «Ещё» появляется, только если сборка знает сервер. Адрес и клиентский ID Google задаются **переменными репозитория** (Settings → Secrets and variables → Actions → **Variables**, не секреты: оба значения всё равно видны в приложении):

| Переменная | Что это |
|---|---|
| `PAYRENT_API_URL` | адрес сервера без слеша в конце, например `https://api.example.com` |
| `GOOGLE_SERVER_CLIENT_ID` | OAuth client ID типа **Web** (тот же, что у сервера в `PAYRENT_GOOGLE_CLIENT_IDS`); кнопка «Войти через Google» скрыта, пока он пуст |

Для входа через Google в том же проекте Google Cloud нужен ещё OAuth-клиент типа **Android** с `app.payrent` и SHA-1 ключа загрузки (и ключа подписи Google Play для сборок из Play). Подробно — `docs/PRODUCTION-KEYS.md` в pay-rent-server.

### Образцы для распознавания (Sentry, на время закрытого теста)

Если пользователь разрешил, приложение само отправляет каждый сохранённый образец (кроп цифр + `sample.json`: подтверждённое значение, кандидаты ML Kit, тип счётчика) по Wi-Fi в **отдельный** проект Sentry. Это мост до своего сервера: к открытому тесту и публикации в Play отправка переезжает на эндпоинт pay-rent-server (тот же интерфейс `SampleSink` в `lib/features/ocr/data/sample_uploader.dart`).

1. В той же организации создать второй проект, например `pay-rent-samples` (тип **Other**). Его DSN — секрет `SENTRY_SAMPLES_DSN`.
2. В проекте: **Settings → Security & Privacy** включить **Prevent Storing of IP Addresses**. Оповещения о новых issues для этого проекта выключить: каждое устройство — одна issue.
3. Создать токен (**Settings → Auth Tokens**, organization token или personal со scope `event:read`, `event:admin`, `project:read`).
4. **Раз в неделю** (Sentry хранит события 30 дней на бесплатном плане) запускать:

   ```
   SENTRY_AUTH_TOKEN=... dart run tool/samples_pull.dart --org <org> --project pay-rent-samples --out build/samples
   ```

   Скрипт скачивает новые образцы в `build/samples/<install>/<event>/` и выполняет запросы на удаление (issue «Delete samples»): удаляет в Sentry issue этого устройства, его папку локально и сам запрос. В политике обещано удаление в течение 7 дней. Образцы в git не класть: репозиторий публичный.

Каждый образец — одно событие в квоте ошибок (5 000 в месяц на бесплатном плане, общая на организацию) и 30–80 КБ из 1 ГБ вложений. Без секрета переключатель «Отправлять образцы автоматически» скрыт и ничего не отправляется.

## 3. Выпустить версию для тестеров

1. Поднять версию в `pubspec.yaml` (`version: 0.2.0+1`, число после `+` не важно) и смержить в `main`.
2. Поставить тег на `main` и запушить:

   ```powershell
   git checkout main; git pull
   git tag v0.2.0
   git push origin v0.2.0
   ```

   Релиз вручную на GitHub не создавать: его создаёт workflow, и с уже существующим релизом он упадёт.
3. Через 10–15 минут на странице **Releases** появится релиз `PayRent 0.2.0` с файлом `pay-rent-0.2.0.apk` и списком изменений из PR.

Workflow проверяет, что тег совпадает с версией в `pubspec.yaml`. Код версии (`versionCode`) — номер запуска workflow, он только растёт, поэтому новая сборка всегда ставится поверх старой.

Ручной запуск (**Actions → Release → Run workflow**) собирает те же файлы плюс `app-release.aab`, но кладёт их только в артефакт запуска, без релиза. Удобно, чтобы проверить сборку.

Шаг «Check the build is signed with the upload key» падает, если сборка вдруг подписана отладочным ключом.

### Локальная release-сборка (необязательно)

Создать `android/key.properties`:

```properties
storeFile=E:/keys/pay-rent-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

и выполнить `flutter build appbundle --release`.

## 4. Тестерам: установка и обновления

Отправить ссылку на последний релиз: `https://github.com/deadbyback/pay-rent/releases/latest`.

1. Открыть ссылку на телефоне, скачать `pay-rent-….apk` в разделе Assets.
2. Открыть файл. Android попросит разрешить установку из браузера или файлового менеджера («Неизвестные источники») — разрешить.
3. Play Защита может предупредить о неизвестном разработчике: «Подробнее → Всё равно установить».
4. При запуске приложение раз в сутки проверяет, есть ли новый релиз, и показывает кнопку «Обновить». Обновление ставится поверх, данные сохраняются.

## 5. Google Play

### Тот же ключ, что и у APK

Чтобы тестеры могли перейти с APK на версию из Play без переустановки, при подключении Play App Signing выбрать **использовать свой ключ подписи приложения** (Use existing app signing key → Export and upload a key from Java keystore) и загрузить `pay-rent-upload.jks` по инструкции Play Console (утилита PEPK). Если позволить Google сгенерировать новый ключ, версия из Play не встанет поверх APK.

### Всё остальное

Аккаунт, карточка, анкеты App content, закрытый тест и загрузка из CI — в `docs/PLAY.md`.
