# PayRent — Публикация в Google Play

Что уже готово в репозитории и что делается руками в Play Console. Подпись, ключ и выпуск APK для тестеров описаны в `docs/RELEASE.md`.

## Что готово

| Что | Где |
|---|---|
| Подписанный App Bundle (AAB) без проверки обновлений через GitHub | `.github/workflows/release.yml`, шаг «Build App Bundle» |
| Загрузка AAB в Play из CI (после первой ручной загрузки) | тот же workflow, шаги «Upload to Google Play» |
| Название, краткое и полное описание, «Что нового» en/uk/ru/pl | `fastlane/metadata/android/<язык>/` |
| Иконка 512×512 и графика 1024×500 | `fastlane/metadata/android/<язык>/images/`, исходники в `tool/store_graphics/` |
| 6 скриншотов телефона на каждый язык, 1080×1920 | `fastlane/metadata/android/<язык>/images/phoneScreenshots/` |
| Политика конфиденциальности на публичном адресе | `docs/PRIVACY.md` → `https://deadbyback.github.io/pay-rent/privacy/` (workflow `pages.yml`) |
| Ответы для «Безопасности данных», рейтинга и деклараций | разделы ниже |

Языки в Play: `en-US` — основной, `uk` — украинский, `ru-RU` — русский, `pl-PL` — польский (тексты без картинок: скриншоты и графика берутся с языка по умолчанию, пока их нет). Структура папок — как у `fastlane supply`, так что позже карточку можно обновлять и из CI.

### Почему в Play-сборке нет проверки обновлений

Правила Play запрещают приложению обновляться в обход Play. Проверка новых версий на GitHub включается только флагом `--dart-define=PAYRENT_GITHUB_UPDATES=true`, который workflow передаёт лишь при сборке APK. В AAB флага нет: пункт «Проверять обновления» скрыт, запросов к GitHub нет. Другие ссылки на оплату или донаты в приложении сейчас тоже отсутствуют (см. `docs/MONETIZATION.md`: в Play — только Play Billing).

## 1. Аккаунт разработчика

1. [play.google.com/console](https://play.google.com/console) → **личный аккаунт**, взнос $25, проверка личности по документу. Занимает от нескольких часов до нескольких дней.
2. Контактный email разработчика будет виден в карточке. Удобно завести отдельный адрес под приложение.
3. У новых личных аккаунтов публикация для всех открывается только после **закрытого теста: минимум 12 тестеров, которые не выходят из теста 14 дней подряд**. Потом в Console появляется кнопка **Apply for production** с короткой анкетой о тесте.

Аккаунт организации от правила 12/14 освобождён, но требует номер D-U-N-S и документы компании; для старта это лишнее.

## 2. Политика конфиденциальности на GitHub Pages (один раз)

1. В репозитории: **Settings → Pages → Build and deployment → Source: GitHub Actions**.
2. **Actions → Pages → Run workflow**. Через минуту страница доступна по адресу `https://deadbyback.github.io/pay-rent/privacy/`.
3. Дальше она обновляется сама при каждом изменении `docs/PRIVACY.md` в `main`.

Этот адрес вставляется в Play Console в двух местах: **App content → Privacy policy** и (необязательно) в карточке.

## 3. Создать приложение

**Home → Create app**: название `PayRent`, язык по умолчанию **English (United States) – en-US**, App, Free, подтвердить декларации.

Бесплатное приложение потом нельзя сделать платным, но встроенные покупки (подписка «Плюс») добавляются в любой момент.

## 4. App content (Policy and programs → App content)

### Privacy policy
`https://deadbyback.github.io/pay-rent/privacy/`

### App access
**All functionality is available without any access restrictions.** Входа нет.

### Ads
**No, my app does not contain ads.**

### Content rating (анкета IARC)
- Email для сертификатов рейтинга, категория **All Other App Types** (не игра, не соцсеть).
- Насилие, сексуальный контент, ненормативная лексика, наркотики, алкоголь, табак, азартные игры, страх: **No** везде.
- «Can users interact or exchange content with other users?» — **No**. Отправка счёта через меню «Поделиться» уходит в другие приложения, внутри PayRent пользователи не общаются.
- «Shares the user's current physical location with other users?» — **No**.
- «Allows users to purchase digital goods?» — **No** (пока нет «Плюс»; когда появится Play Billing, анкету обновить).
- «Is it a web browser or search engine?» — **No**.

Ожидаемый результат: IARC 3+, PEGI 3, ESRB Everyone.

### Target audience and content
Возраст: только **18 and over**. Приложение для тех, кто платит за жильё; выбор младших групп включает требования программы Families. На вопрос о привлекательности для детей — **No**.

### News apps
**No.**

### Government apps
**No.** Приложение не связано с поставщиками и госорганами (это сказано и в полном описании).

### Financial features
**My app doesn't provide any financial features.** PayRent не проводит платежи, не даёт кредиты и не хранит платёжные данные: он только считает суммы и отмечает оплаты, сделанные в другом месте. Ни одна категория формы (банкинг, кредиты, платежи, переводы, крипта, инвестиции, страхование, финсоветы) к нему не относится.

### Health apps
**My app does not have any health features.**

### Data safety

Основа — реальные потоки данных, они же описаны в `docs/PRIVACY.md`. Если они меняются (облако, вход через Google, Play Billing), форму и политику обновлять вместе.

**Общие вопросы**

| Вопрос | Ответ |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (Sentry и геокодер — только HTTPS) |
| Which of the following methods of account creation does your app support? | **My app does not allow users to create an account** |
| Do you provide a way for users to request that their data is deleted? | **Yes** — через issue на GitHub или email из карточки. URL для удаления данных: страница политики, раздел «Deleting your data» |

**Типы данных.** «Shared» везде **No**: Sentry и геокодер — поставщики услуг, которые обрабатывают данные по поручению разработчика, это не считается передачей третьим лицам.

| Категория → тип | Collected | Ephemeral | Required / optional | Purpose | Откуда |
|---|---|---|---|---|---|
| App info and performance → **Crash logs** | Yes | No | Optional (выключается в «Ещё») | Analytics, App functionality | отчёты Sentry |
| App info and performance → **Diagnostics** | Yes | No | Optional | Analytics, App functionality | модель телефона, версия Android, размер экрана в отчётах |
| App activity → **App interactions** | Yes | No | Optional | Analytics | цепочка последних действий (открытые экраны) в отчёте о падении; метрики теста дизайна по согласию (docs/EXPERIMENTS.md) |
| App activity → **Other user-generated content** | Yes | No | Optional | App functionality | текст отзыва |
| Device or other IDs → **Device or other IDs** | Yes | No | Optional | Analytics | случайный ID установки, который создаёт Sentry SDK; случайный ID тестера в метриках теста дизайна |
| Photos and videos → **Photos** | Yes | No | Optional | App functionality | фото, которое пользователь сам прикладывает к отзыву |
| Personal info → **Email address** | Yes | No | Optional | App functionality | необязательное поле «Контакт» в отзыве |
| Photos and videos → **Photos** (образцы) | Yes | No | Optional (согласие после первого скана, выключается в «Резервной копии») | App functionality | кроп с цифрами счётчика из образца для распознавания; в той же строке, что фото к отзыву |
| App activity → **Other user-generated content** (образцы) | Yes | No | Optional | App functionality | подтверждённое значение показания и тип счётчика в образце |
| Device or other IDs → **Device or other IDs** (образцы) | Yes | No | Optional | App functionality | случайный ID образцов, только чтобы удалить их вместе |
| Location → **Precise location** | Yes | **Yes** | Optional | App functionality | «Найти на карте»: координаты метки уходят встроенному геокодеру Android (обычно Google) и нигде не хранятся |

Что **не** собирается (кроме образцов для распознавания, если пользователь согласился, см. строки выше): показания, фото счётчиков, суммы, тарифы, адреса (адрес хранится только на телефоне), контакты, файлы, аудио, финансовая информация. Распознавание с фото — на устройстве (ML Kit); наружу уходят только образцы по согласию. Когда образцы переедут на свой сервер, строки остаются, меняется только получатель. Тайлы карты OpenStreetMap сервер видит вместе с IP, но приложение не передаёт туда никаких данных о пользователе, поэтому в форму это не входит.

«Местоположение» — консервативный ответ: геокодер — системная служба, и можно спорить, что приложение само ничего не передаёт. Указать его безопаснее, чем получить отказ на проверке за расхождение с политикой.

### Разрешения, требующие деклараций
Нет. Приложение не запрашивает точные будильники, доступ ко всем фото/медиа, фоновое местоположение, SMS, звонки и установку пакетов. Местоположение — только когда приложение открыто, по нажатию «Найти на карте»; камера — для съёмки счётчика.

## 5. Карточка (Grow users → Store presence → Main store listing)

1. **App name / Short description / Full description** — скопировать из `fastlane/metadata/android/en-US/` (`title.txt`, `short_description.txt`, `full_description.txt`).
2. **App icon** — `images/icon.png`, **Feature graphic** — `images/featureGraphic.png`.
3. **Phone screenshots** — 6 файлов из `images/phoneScreenshots/` в порядке номеров. Планшетные скриншоты необязательны.
4. **Translations → Add translations**: Ukrainian (`uk`) и Russian (`ru-RU`), для каждого — тексты и картинки из своей папки.
5. **Store settings**: категория **House & Home** (запасной вариант — Productivity), теги — budgeting/utilities по желанию, email разработчика.
6. **Countries / regions**: на закрытый тест — Украина; для релиза можно добавить страны, где живут украинцы (Польша, Германия, Чехия): приложение работает и там, но тарифы и поставщики — украинские.

### Обновить скриншоты и графику

```sh
# скриншоты: рендерятся во flutter-тесте, устройство не нужно
flutter test --run-skipped --tags store-screenshots --update-goldens
# иконка и графика 1024×500 (Node + Playwright с Chromium)
node tool/store_graphics/render.mjs
```

Данные на скриншотах — пример из `test/store_screenshots/store_screenshots_test.dart`. Строки интерфейса берутся из arb-файлов, поэтому после изменения экранов скриншоты обновляются той же командой.

## 6. Первая сборка в закрытый тест

1. **Actions → Release → Run workflow** (трек `none`) → дождаться конца → скачать артефакт `pay-rent-release-<N>` → `app-release.aab`.
2. **Test and release → Testing → Closed testing → Create track** (или трек **Alpha**, он и есть закрытый тест).
3. **Countries/regions**: Украина. **Testers**: список email (Gmail тестеров) или Google-группа. Группа удобнее: тестеры вступают сами, а список в Console не трогается.
4. **Create release** → при первом релизе Play попросит настроить **Play App Signing**: выбрать **Use a different key → Export and upload a key from Java keystore** и загрузить `E:\keys\pay-rent-upload.jks` через утилиту PEPK по инструкции в Console. Тогда версия из Play встанет поверх APK у нынешних тестеров. Подробнее — `docs/RELEASE.md`, раздел 5.
5. Загрузить `app-release.aab`, «Что нового» — из `changelogs/default.txt` трёх языков. **Next → Save → Send for review** (вкладка Publishing overview).
6. Проверка: от нескольких часов до нескольких дней. После одобрения на вкладке **Testers** появится ссылка для участия: тестер открывает её под своим Google-аккаунтом, жмёт «Стать тестировщиком» и ставит приложение из Play.

Отсчёт 14 дней идёт с момента, когда в тесте 12 человек, установивших приложение. Лучше набрать 15–20: если кто-то выйдет, счёт не обнулится. Тестеры, которые сейчас ставят APK из GitHub, переходят на Play-версию без потери данных (тот же ключ подписи), но после этого перестают получать подсказки об обновлении с GitHub — их обновляет Play.

## 7. Дальнейшие сборки из CI (необязательно)

Чтобы не загружать AAB руками:

1. **Google Cloud Console** → проект → **APIs & Services → Enable APIs** → *Google Play Android Developer API*.
2. **IAM → Service accounts → Create**, роль не нужна. **Keys → Add key → JSON** — скачать файл.
3. **Play Console → Users and permissions → Invite new users** → email сервисного аккаунта, доступ к приложению PayRent: *Release to testing tracks* (и *Release to production*, когда понадобится).
4. GitHub → **Settings → Secrets and variables → Actions**:
   - секрет `PLAY_SERVICE_ACCOUNT_JSON` — содержимое JSON-файла целиком;
   - переменная (вкладка **Variables**) `PLAY_TRACK` = `alpha`, если каждый тег `v*` должен сразу уходить в закрытый тест. Без переменной теги выпускают только APK на GitHub.
5. Ручной запуск **Release** с выбором трека (`internal`, `alpha`, `beta`, `production`) собирает и загружает AAB в этот трек. Файл R8-маппинга загружается вместе с ним, так что падения в Play Console расшифрованы.

API принимает загрузки только после первой ручной загрузки (шаг 6). `versionCode` = номер запуска workflow, он только растёт, поэтому Play не отвергнет сборку из-за повторного кода.

## 8. Перед заявкой на production

- 14 дней закрытого теста с 12+ тестерами прошли.
- В анкете **Apply for production** рассказать, как набирали тестеров, какие отзывы получили и что исправили (отзывы и падения — из Sentry).
- Возрастной рейтинг, Data safety и политика актуальны (особенно если к тому времени появились вход, облако или «Плюс»).
- Скриншоты обновлены под текущий интерфейс.
