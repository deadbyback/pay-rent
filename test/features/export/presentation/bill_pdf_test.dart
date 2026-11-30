import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/export/presentation/bill_pdf.dart';
import 'package:pay_rent/features/export/presentation/bill_texts.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/l10n/l10n.dart';

Future<List<int>> _png() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    const Rect.fromLTWH(0, 0, 40, 30),
    Paint()..color = const Color(0xFF1F6FD1),
  );
  final image = await recorder.endRecording().toImage(40, 30);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  testWidgets('builds a PDF with photos in every language', (tester) async {
    await tester.runAsync(() async {
      await initializeDateFormatting();
      final dir = await Directory.systemTemp.createTemp('pdf_test');
      addTearDown(() => dir.delete(recursive: true));
      final photoPath = '${dir.path}/w.png';
      await File(photoPath).writeAsBytes(await _png());
      final meter = Meter(
        id: 'w',
        propertyId: 'p',
        type: MeterType.coldWater,
        unit: 'm3',
        digits: 5,
        fractionDigits: 3,
        installedAt: DateTime.utc(2026, 8),
        initialValue: Decimal.parse('100'),
        serial: '12345',
      );
      final document = BillDocument(
        property: const Property(
          id: 'p',
          name: 'Квартира',
          role: PropertyRole.tenant,
          address: 'вул. Хрещатик, 1',
        ),
        statement: Statement(
          propertyId: 'p',
          period: BillingPeriod.of(2026, 11),
          status: StatementStatus.closed,
          paid: const Money.minor(7053),
          lines: [
            StatementLine(
              chargeId: 'c',
              title: 'Холодна вода',
              kind: ChargeKind.perUnit,
              unit: 'm3',
              meterId: 'w',
              quantity: Decimal.parse('3.5'),
              unitPrice: Decimal.parse('30.384'),
              amount: const Money.minor(10634),
              prevValue: Decimal.parse('103.5'),
              currValue: Decimal.parse('107'),
              adjustment: const Money.minor(-500),
              comment: 'Перерахунок',
            ),
          ],
        ),
        readings: [
          MeterReadingRow(
            meter: meter,
            previousDate: DateTime.utc(2026, 10, 30),
            previous: Decimal.parse('103.5'),
            currentDate: DateTime.utc(2026, 11, 28),
            current: Decimal.parse('107'),
            usage: Decimal.parse('3.5'),
            photos: [
              EvidencePhoto(
                path: photoPath,
                takenAt: DateTime.utc(2026, 11, 28, 9),
                readingId: 'r',
                sha256: 'ab' * 32,
              ),
            ],
          ),
        ],
      );
      final fonts = await PdfFonts.load();
      for (final locale in AppLocalizations.supportedLocales) {
        final texts = BillTexts(lookupAppLocalizations(locale));
        final withPhotos = await buildBillPdf(
          document,
          texts,
          fonts: fonts,
          createdAt: DateTime.utc(2026, 11, 29),
        );
        final without = await buildBillPdf(
          document,
          texts,
          fonts: fonts,
          createdAt: DateTime.utc(2026, 11, 29),
          photos: false,
        );
        expect(ascii.decode(withPhotos.sublist(0, 5)), '%PDF-');
        expect(withPhotos.length, greaterThan(without.length));
        if (Platform.environment['EXPORT_DUMP'] case final dump?) {
          File('$dump/bill-${locale.languageCode}.pdf')
              .writeAsBytesSync(withPhotos);
        }
      }
    });
  });
}
