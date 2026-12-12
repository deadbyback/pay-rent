# PayRent — Privacy Policy

Effective: 2026-12-06

PayRent is a personal app for tracking utility meter readings and monthly bills. It is local-first: there are no accounts, and your data stays on your phone.

## Data that stays on your phone

Properties, meters, readings, meter photos, tariffs, bills, payments and reminders are stored only on your device. The app never uploads them, except the recognition samples described below, and only if you allow it. They leave the phone only when you choose to: when you share an exported bill (PDF or image) or a backup file through the system share menu, they go to the app and recipient you pick.

**Finding your address on the map.** This happens only when you tap **Find on the map** in your home's details. The map is OpenStreetMap: map tiles for the area on screen are downloaded from the OpenStreetMap Foundation's tile server (`tile.openstreetmap.org`), which sees which part of the map you view and your IP address. If you allow location access, the app reads your position once to open the map there; it never tracks location in the background. When you confirm the pin, its coordinates are sent to your phone's built-in geocoder (on most Android phones it is provided by Google) to look up the street, house, city and region. The coordinates are not stored or sent anywhere else; only the address and region you keep are saved on the phone, like the rest of your data.

Meter photos are recognized on the device (Google ML Kit on-device text recognition). Photos are not sent to Google or anyone else for recognition.

## Data sent to the developer

**Crash reports.** When the app crashes or hits an error, it sends a report to [Sentry](https://sentry.io) (servers in the EU, Germany): the error and where in the code it happened, the app version, the phone model, Android version, screen size, a list of recent app actions such as screens opened, and a random installation ID that the crash reporting library creates on first launch. The ID only tells reports from one installation apart (for example, to see how many phones hit the same error); it is not linked to your name, account or any other ID, and reinstalling the app creates a new one. Reports contain no meter readings, photos, amounts, addresses, names or other content you entered. You can turn crash reports off in **More → Send crash reports**.

**Recognition samples, if you allow it.** After you save your first reading taken from a photo, the app asks whether it may keep recognition samples and send them to the developer. A sample is the cropped part of the photo that shows the meter's digits, the value you saved, what the app recognized, the meter type (for example cold water), its number of digits and the day it was taken. It contains no address, meter serial number, account number, name, location or other part of the photo. If you agree, samples are sent by themselves, over Wi-Fi only, to a separate project at [Sentry](https://sentry.io) (servers in the EU, Germany) that is used only for this. They carry a random ID made only for samples, so that all samples from your phone can be deleted together; it is not the crash reports ID and is not linked to you. Samples are used only to measure and improve reading recognition, including training a recognition model. You can stop sending in **More → Backup → Send samples automatically**; turning it off, turning off **Keep scanned digits** or tapping **Delete samples** also asks for the samples already sent to be deleted, which the developer does within 7 days. Samples are copied from Sentry to the developer's storage for training and are kept until you ask for their deletion this way or the recognition work ends.

**Feedback you send.** When you use **More → Send feedback**, your message, the contact you optionally enter, the photo you optionally attach, the app version and the phone model are sent to Sentry. With crash reports turned off, feedback opens in the share menu instead and goes to the app you pick.

**Design test (only if you agree).** While the developer compares the classic and the new design, testers use each one for a period and then keep the one they prefer. The design switches on the phone; joining the test sends nothing. Only if you tap **Help** when asked, or turn on **More → Help compare designs**, the app sends anonymous usage numbers to Sentry, together with crash reports: which design is on and why (scheduled or picked by you), the test period and day, whether a reading was typed, recognized or recognized and corrected, how many seconds entering it took, when a bill is opened or shared and in which format, one mark per day the app is used, design switches, the 1–5 scores you give and the design you keep. Each number carries a random tester ID created for the test, so that both designs can be compared for the same person; it is not linked to the crash-report installation ID, your name or anything else. No readings, amounts, photos, addresses, names or other content you entered are sent. It works only while crash reports are on, and you can turn it off at any time. The app reads whether the test is running from a small file on the project's GitHub Pages site (`deadbyback.github.io`); that request contains nothing about you.

**Update checks.** Builds installed from GitHub ask the GitHub Releases page once a day whether a new version exists. The request contains no information about you or your data. You can turn it off in **More → Check for updates**.

Like any internet request, these reach the server together with your IP address. The developer has turned off storing IP addresses in Sentry.

Crash reports, feedback and design-test numbers are kept for up to 90 days, used only to fix bugs and improve the app, and never sold or shared with third parties for advertising. The app has no ads and no advertising or tracking analytics; the design-test numbers above are the only usage statistics, and only with your consent.

## Legal bases and your rights (EU/EEA, GDPR)

This section applies if you use PayRent in the European Union or the European Economic Area, for example in Poland.

**Who is responsible.** The developer of PayRent (GitHub account `deadbyback`) decides why and how the data described above is processed. Contact: open an issue at <https://github.com/deadbyback/pay-rent/issues> or use the contact in the Google Play listing.

**Why and on what basis.**
- Recognition samples and the design test: your **consent** (Art. 6(1)(a) GDPR). You give it in the app and can withdraw it at any time in **More → Backup** or **More → Help compare designs**; withdrawing does not affect processing done before.
- Crash reports and feedback: the developer's **legitimate interest** in finding and fixing errors (Art. 6(1)(f)). The reports contain no content you entered, and you can turn them off in **More → Send crash reports**.
- Everything stored only on your phone is not processed by the developer.

**Where data goes.** Sentry servers in the EU (Germany). Map tiles come from the OpenStreetMap Foundation, and the address lookup goes to your phone's built-in geocoder (on most Android phones provided by Google); both are described above.

**Your rights.** You can ask for access to, correction or deletion of data about you, restriction or objection to processing, and, where processing is based on consent, withdraw it. Because the data carries only random IDs, to find yours we may ask you to send the ID shown in the app or in your report. You can also complain to the data protection authority of your country; in Poland it is the President of the Personal Data Protection Office (UODO, <https://uodo.gov.pl>).

**Retention.** As stated above: crash reports, feedback and design-test numbers up to 90 days; recognition samples until you ask for their deletion (done within 7 days) or the recognition work ends.

## Permissions

- **Camera** — to photograph meters. Optional: readings can be typed in.
- **Notifications** — reminders to submit readings and pay bills.
- **Location** (optional) — asked only when you tap **Find on the map**, to open the map at your position. Without it you move the map by hand or type the address.
- **Internet** — crash reports, feedback, recognition samples if you allow them, update checks and the map described above.

## Deleting your data

Uninstalling the app deletes everything stored on the phone. Recognition samples you sent are deleted when you turn sending off or delete the samples in **More → Backup**, as described above. To have crash reports, feedback or design-test numbers deleted, open an issue at <https://github.com/deadbyback/pay-rent/issues> or write to the contact in the Google Play listing.

## Children

The app is not intended for children under 13.

## Changes

Changes to this policy are published in this file. The date at the top shows the latest version.

---

# PayRent — Політика конфіденційності (коротко)

PayRent зберігає житло, лічильники, показники, фото, тарифи й рахунки лише на вашому телефоні. Застосунок не має акаунтів і нічого з цього не вивантажує. Дані залишають телефон лише тоді, коли ви самі ділитеся рахунком (PDF чи зображення) або резервною копією.

Розробнику надсилаються лише:

- **звіти про збої** до Sentry (сервери в ЄС): помилка, версія застосунку, модель телефону, версія Android і випадковий ідентифікатор встановлення, без ваших показників, фото й сум. Вимикається в **Ще → Надсилати звіти про збої**;
- **відгуки**, які ви надсилаєте самі: текст, контакт і фото за бажанням;
- **зразки для розпізнавання**, якщо ви дозволили: вирізана частина фото лише з цифрами лічильника, збережене значення, те, що розпізнав застосунок, і тип лічильника, без адреси, номера лічильника й інших даних про вас. Надсилаються самі, лише через Wi-Fi, до окремого проєкту Sentry (ЄС). Вимкнути надсилання й видалити вже надіслані зразки можна в **Ще → Резервна копія**;
- **тест дизайну, лише за вашою згодою**: анонімні цифри (який дизайн увімкнено, скільки секунд займає показник, відкриття й надсилання рахунків, ваші оцінки 1–5 і обраний дизайн) з випадковим ідентифікатором тестера, без показників, сум, фото й адрес. Працює лише разом зі звітами про збої, вимикається в **Ще → Допомагати порівнювати дизайни**;
- **перевірка оновлень** у збірках із GitHub: раз на добу, без жодних даних про вас.

**Пошук адреси на мапі** працює лише після натискання «Знайти на мапі»: мапа завантажується з OpenStreetMap, місцезнаходження зчитується один раз (якщо ви дозволили), а координати обраної точки йдуть лише до вбудованого геокодера телефона (зазвичай Google), щоб визначити адресу. Координати не зберігаються, на телефоні лишаються тільки адреса й область.

Реклами й рекламної аналітики немає; цифри тесту дизайну надсилаються лише за згодою. Щоб видалити надіслані звіти чи відгуки, створіть issue на <https://github.com/deadbyback/pay-rent/issues>.

---

# PayRent — Polityka prywatności (skrót)

PayRent przechowuje mieszkania, liczniki, odczyty, zdjęcia, taryfy i rachunki wyłącznie na Twoim telefonie. Aplikacja nie ma kont i niczego stąd nie wysyła. Dane opuszczają telefon tylko wtedy, gdy sam udostępniasz rachunek (PDF lub obraz) albo kopię zapasową.

Twórcy aplikacji trafia tylko:

- **raport o awarii** do Sentry (serwery w UE, Niemcy): błąd, wersja aplikacji, model telefonu, wersja Androida i losowy identyfikator instalacji, bez Twoich odczytów, zdjęć i kwot. Wyłączysz go w **Więcej → Wysyłaj raporty o awariach**;
- **opinia**, którą wysyłasz sam: tekst oraz opcjonalnie kontakt i zdjęcie;
- **próbki do rozpoznawania**, jeśli na to pozwolisz: wycięty fragment zdjęcia tylko z cyframi licznika, zapisana wartość, to, co rozpoznała aplikacja, i typ licznika, bez adresu, numeru licznika i innych danych o Tobie. Wysyłane automatycznie, tylko przez Wi-Fi, do osobnego projektu Sentry (UE). Wyłączysz wysyłanie i usuniesz wysłane próbki w **Więcej → Kopia zapasowa**;
- **test wyglądu, tylko za Twoją zgodą**: anonimowe liczby (który wygląd jest włączony, ile sekund trwa wpisanie odczytu, otwarcie i udostępnienie rachunków, Twoje oceny 1–5 i wybrany wygląd) z losowym identyfikatorem testera, bez odczytów, kwot, zdjęć i adresów. Działa tylko razem z raportami o awariach, wyłączysz go w **Więcej → Pomóż porównać wyglądy**;
- **sprawdzanie aktualizacji** w wersjach z GitHuba: raz na dobę, bez żadnych danych o Tobie.

**Wyszukiwanie adresu na mapie** działa tylko po dotknięciu „Znajdź na mapie”: mapa pochodzi z OpenStreetMap, lokalizacja jest odczytywana jeden raz (jeśli pozwolisz), a współrzędne wybranego punktu trafiają tylko do wbudowanego geokodera telefonu (zwykle Google), by ustalić adres. Współrzędne nie są zapisywane.

**Podstawy prawne (RODO).** Próbki i test wyglądu: Twoja zgoda (art. 6 ust. 1 lit. a), możesz ją wycofać w każdej chwili. Raporty o awariach i opinie: uzasadniony interes twórcy w naprawianiu błędów (art. 6 ust. 1 lit. f). Masz prawo dostępu, sprostowania, usunięcia, ograniczenia przetwarzania i sprzeciwu oraz prawo wniesienia skargi do Prezesa Urzędu Ochrony Danych Osobowych (UODO, <https://uodo.gov.pl>). Raporty, opinie i liczby testu przechowujemy do 90 dni; próbki do czasu Twojej prośby o usunięcie (do 7 dni) lub zakończenia prac nad rozpoznawaniem. Administrator: twórca PayRent (konto GitHub `deadbyback`), kontakt przez <https://github.com/deadbyback/pay-rent/issues> lub dane w sklepie Google Play.

Aplikacja nie ma reklam ani reklamowej analityki. Aby usunąć wysłane raporty lub opinie, utwórz zgłoszenie (issue) pod adresem <https://github.com/deadbyback/pay-rent/issues>.
