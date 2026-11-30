# Pay Rent — Privacy Policy

Effective: 2026-12-01

Pay Rent is a personal app for tracking utility meter readings and monthly bills. It is local-first: there are no accounts, and your data stays on your phone.

## Data that stays on your phone

Properties, meters, readings, meter photos, tariffs, bills, payments and reminders are stored only on your device. The app never uploads them. They leave the phone only when you choose to: when you share an exported bill (PDF or image) or a backup file through the system share menu, they go to the app and recipient you pick.

**Finding your address on the map.** This happens only when you tap **Find on the map** in your home's details. The map is OpenStreetMap: map tiles for the area on screen are downloaded from the OpenStreetMap Foundation's tile server (`tile.openstreetmap.org`), which sees which part of the map you view and your IP address. If you allow location access, the app reads your position once to open the map there; it never tracks location in the background. When you confirm the pin, its coordinates are sent to your phone's built-in geocoder (on most Android phones it is provided by Google) to look up the street, house, city and region. The coordinates are not stored or sent anywhere else; only the address and region you keep are saved on the phone, like the rest of your data.

Meter photos are recognized on the device (Google ML Kit on-device text recognition). Photos are not sent to Google or anyone else for recognition.

## Data sent to the developer

**Crash reports.** When the app crashes or hits an error, it sends a report to [Sentry](https://sentry.io) (servers in the EU, Germany): the error and where in the code it happened, the app version, the phone model, Android version, screen size and a list of recent app actions such as screens opened. Reports contain no meter readings, photos, amounts, addresses, names or other content you entered. You can turn crash reports off in **More → Send crash reports**.

**Feedback you send.** When you use **More → Send feedback**, your message, the contact you optionally enter, the photo you optionally attach, the app version and the phone model are sent to Sentry. With crash reports turned off, feedback opens in the share menu instead and goes to the app you pick.

**Update checks.** Builds installed from GitHub ask the GitHub Releases page once a day whether a new version exists. The request contains no information about you or your data. You can turn it off in **More → Check for updates**.

Like any internet request, these reach the server together with your IP address. The developer has turned off storing IP addresses in Sentry.

Crash reports and feedback are kept for up to 90 days, used only to fix bugs and improve the app, and never sold or shared with third parties for advertising. The app has no ads and no analytics.

## Permissions

- **Camera** — to photograph meters. Optional: readings can be typed in.
- **Notifications** — reminders to submit readings and pay bills.
- **Location** (optional) — asked only when you tap **Find on the map**, to open the map at your position. Without it you move the map by hand or type the address.
- **Internet** — crash reports, feedback, update checks and the map described above.

## Deleting your data

Uninstalling the app deletes everything stored on the phone. To have crash reports or feedback deleted, open an issue at <https://github.com/deadbyback/pay-rent/issues> or write to the contact in the Google Play listing.

## Children

The app is not intended for children under 13.

## Changes

Changes to this policy are published in this file. The date at the top shows the latest version.

## For the Google Play Data safety form

- Data collected: **App info and performance → Crash logs, Diagnostics**; **App activity → Other user-generated content** (feedback text); **Photos** (optional, only in feedback); **Device or other IDs** — no.
- Purpose: App functionality, Analytics (crash diagnostics). Not shared with third parties (Sentry is a service provider).
- Collection is optional: crash reports can be turned off, feedback is user-initiated.
- Data is encrypted in transit. Users can request deletion.

---

# Pay Rent — Політика конфіденційності (коротко)

Pay Rent зберігає житло, лічильники, показники, фото, тарифи й рахунки лише на вашому телефоні. Застосунок не має акаунтів і нічого з цього не вивантажує. Дані залишають телефон лише тоді, коли ви самі ділитеся рахунком (PDF чи зображення) або резервною копією.

Розробнику надсилаються лише:

- **звіти про збої** до Sentry (сервери в ЄС): помилка, версія застосунку, модель телефону та версія Android, без ваших показників, фото й сум. Вимикається в **Ще → Надсилати звіти про збої**;
- **відгуки**, які ви надсилаєте самі: текст, контакт і фото за бажанням;
- **перевірка оновлень** у збірках із GitHub: раз на добу, без жодних даних про вас.

**Пошук адреси на мапі** працює лише після натискання «Знайти на мапі»: мапа завантажується з OpenStreetMap, місцезнаходження зчитується один раз (якщо ви дозволили), а координати обраної точки йдуть лише до вбудованого геокодера телефона (зазвичай Google), щоб визначити адресу. Координати не зберігаються, на телефоні лишаються тільки адреса й область.

Реклами й аналітики немає. Щоб видалити надіслані звіти чи відгуки, створіть issue на <https://github.com/deadbyback/pay-rent/issues>.
