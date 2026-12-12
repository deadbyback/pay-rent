import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pay_rent/app/theme/utility_colors.dart';
import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/export/presentation/bill_texts.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_type_style.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Fonts embedded in exported PDFs: Rubik at two weights, with
/// Cyrillic and the hryvnia sign.
class PdfFonts {
  const new({required this.regular, required this.bold});

  final pw.Font regular;
  final pw.Font bold;

  static Future<PdfFonts> load() async {
    Future<pw.Font> font(String name) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/export/$name'));
    return PdfFonts(
      regular: await font('Rubik-Regular.ttf'),
      bold: await font('Rubik-Bold.ttf'),
    );
  }
}

// Paper stays white so the bill prints well; the Brand theme shows in the
// ink, the gradient plate of the total and the rule under the title.
const _primary = PdfColor.fromInt(0xFF1E0F2E);
const _onSurface = PdfColor.fromInt(0xFF1B1822);
const _muted = PdfColor.fromInt(0xFF5E5A68);
const _line = PdfColor.fromInt(0xFFD9D6DF);
const _error = PdfColor.fromInt(0xFFBA1A1A);
const _warning = PdfColor.fromInt(0xFFFFF1D6);
const _plateFrom = PdfColor.fromInt(0xFFFFA17A);
const _plateTo = PdfColor.fromInt(0xFFA58CFF);
const _onPlate = PdfColor.fromInt(0xFF1E0F2E);

PdfColor _color(int argb) => PdfColor.fromInt(argb);

PdfColor _accent(Meter? meter) => meter == null
    ? _muted
    : _color(meter.type.palette(UtilityColors.light).accent.toARGB32());

/// Builds the bill as a PDF (FR-22): property and month, charges, meter
/// readings, payment, and the meter photos with the time they were taken.
Future<Uint8List> buildBillPdf(
  BillDocument document,
  BillTexts texts, {
  required PdfFonts fonts,
  required DateTime createdAt,
  bool photos = true,
}) async {
  final l10n = texts.l10n;
  final s = document.statement;
  final meters = {for (final r in document.readings) r.meter.id: r.meter};
  final pdf = pw.Document(
    title: '${l10n.docSubtitle} · ${texts.period(s)}',
    creator: 'PayRent',
    theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
  );
  const small = pw.TextStyle(fontSize: 9, color: _muted);
  const body = pw.TextStyle(fontSize: 10, color: _onSurface);
  const bold = pw.TextStyle(
    fontSize: 10,
    color: _onSurface,
    fontWeight: pw.FontWeight.bold,
  );

  pw.Widget footer(pw.Context context) => pw.Container(
    margin: const pw.EdgeInsets.only(top: 12),
    padding: const pw.EdgeInsets.only(top: 6),
    decoration: const pw.BoxDecoration(
      border: pw.Border(top: pw.BorderSide(color: _line, width: 0.5)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(l10n.docMadeWith(texts.date(createdAt)), style: small),
        pw.Text(
          l10n.docPage(context.pageNumber, context.pagesCount),
          style: small,
        ),
      ],
    ),
  );

  pw.Widget section(String title) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 20, bottom: 8),
    child: pw.Text(
      title,
      style: const pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: _primary,
      ),
    ),
  );

  pw.Widget cell(
    String text, {
    pw.TextStyle? style,
    pw.TextAlign align = pw.TextAlign.left,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    child: pw.Text(text, style: style ?? body, textAlign: align),
  );

  pw.Widget dotted(String text, PdfColor color, {pw.TextStyle? style}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              width: 7,
              height: 7,
              margin: const pw.EdgeInsets.only(top: 2.5, right: 6),
              decoration: pw.BoxDecoration(
                color: color,
                shape: pw.BoxShape.circle,
              ),
            ),
            pw.Expanded(child: pw.Text(text, style: style ?? body)),
          ],
        ),
      );

  const headerRow = pw.BoxDecoration(
    border: pw.Border(bottom: pw.BorderSide(color: _primary)),
  );
  const row = pw.BoxDecoration(
    border: pw.Border(bottom: pw.BorderSide(color: _line, width: 0.5)),
  );

  final payment = texts.payment(s);
  final property = document.property;
  final content = <pw.Widget>[
    pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                texts.period(s),
                style: const pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                  color: _onSurface,
                ),
              ),
              pw.Text(l10n.docSubtitle, style: small),
              pw.SizedBox(height: 8),
              pw.Text(property.name, style: bold),
              if (property.address case final address? when address.isNotEmpty)
                pw.Text(address, style: body),
            ],
          ),
        ),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: pw.BoxDecoration(
            gradient: const pw.LinearGradient(
              begin: pw.Alignment.topLeft,
              end: pw.Alignment.bottomRight,
              colors: [_plateFrom, _plateTo],
            ),
            borderRadius: pw.BorderRadius.circular(12),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                l10n.statementTotal,
                style: const pw.TextStyle(fontSize: 9, color: _onPlate),
              ),
              pw.Text(
                texts.money.format(s.total),
                style: const pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: _onPlate,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
    // A thin gradient rule: the mark of the Brand theme on paper.
    pw.Container(
      height: 2,
      margin: const pw.EdgeInsets.only(top: 12),
      decoration: const pw.BoxDecoration(
        gradient: pw.LinearGradient(colors: [_plateFrom, _plateTo]),
      ),
    ),
    if (s.isDraft)
      pw.Container(
        margin: const pw.EdgeInsets.only(top: 12),
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          color: _warning,
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Text(l10n.docDraft, style: body),
      ),
    section(l10n.docCharges),
    pw.Table(
      columnWidths: const {
        0: pw.FlexColumnWidth(3),
        1: pw.FlexColumnWidth(4),
        2: pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          decoration: headerRow,
          children: [
            cell(l10n.docService, style: small),
            cell(l10n.docCalculation, style: small),
            cell(l10n.docAmount, style: small, align: pw.TextAlign.right),
          ],
        ),
        for (final line in s.lines)
          pw.TableRow(
            decoration: row,
            children: [
              dotted(line.title, _accent(meters[line.meterId])),
              cell(
                // The embedded Rubik has no arrow glyph.
                texts.lineDetail(line).replaceAll('→', '–'),
                style: line.issue == null
                    ? small
                    : small.copyWith(color: _error),
              ),
              cell(texts.lineTotal(line), align: pw.TextAlign.right),
            ],
          ),
        pw.TableRow(
          children: [
            cell(l10n.statementTotal, style: bold),
            cell(''),
            cell(
              texts.money.format(s.total),
              style: bold,
              align: pw.TextAlign.right,
            ),
          ],
        ),
      ],
    ),
    if (payment != null)
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 4),
        child: pw.Text(
          payment,
          style: s.needsPayment ? body.copyWith(color: _error) : body,
        ),
      ),
    if (document.readings.isNotEmpty) ...[
      section(l10n.docReadings),
      pw.Table(
        columnWidths: const {
          0: pw.FlexColumnWidth(3),
          1: pw.FlexColumnWidth(2),
          2: pw.FlexColumnWidth(2),
          3: pw.FlexColumnWidth(2),
        },
        children: [
          pw.TableRow(
            decoration: headerRow,
            children: [
              cell(l10n.docMeter, style: small),
              cell(l10n.docPrevious, style: small, align: pw.TextAlign.right),
              cell(l10n.docCurrent, style: small, align: pw.TextAlign.right),
              cell(l10n.docUsage, style: small, align: pw.TextAlign.right),
            ],
          ),
          for (final r in document.readings)
            pw.TableRow(
              decoration: row,
              children: [
                dotted(texts.meterName(r.meter), _accent(r.meter)),
                _valueCell(
                  texts.values(r.previous, r.previousNight),
                  texts.shortDate(r.previousDate),
                  body,
                  small,
                ),
                _valueCell(
                  texts.values(r.current, r.currentNight),
                  texts.shortDate(r.currentDate),
                  body,
                  small,
                ),
                cell(texts.usage(r), style: bold, align: pw.TextAlign.right),
              ],
            ),
        ],
      ),
    ],
  ];

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(40, 40, 40, 28),
      footer: footer,
      build: (context) => content,
    ),
  );

  if (photos) {
    final images = <(EvidencePhoto, Meter, pw.ImageProvider)>[];
    for (final r in document.readings) {
      for (final photo in r.photos) {
        final file = File(photo.path);
        if (!file.existsSync()) continue;
        images.add((photo, r.meter, pw.MemoryImage(await file.readAsBytes())));
      }
    }
    if (images.isNotEmpty) {
      pw.Widget tile((EvidencePhoto, Meter, pw.ImageProvider) item) {
        final (photo, meter, image) = item;
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              height: 300,
              alignment: pw.Alignment.center,
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _line, width: 0.5),
              ),
              child: pw.Image(image),
            ),
            pw.SizedBox(height: 4),
            dotted(texts.meterName(meter), _accent(meter), style: bold),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 17),
              child: pw.Text(
                l10n.docPhotoTaken(texts.dateTime(photo.takenAt)),
                style: small,
              ),
            ),
            if (photo.sha256 case final hash?)
              pw.Padding(
                padding: const pw.EdgeInsets.only(left: 17),
                child: pw.Text(
                  'SHA-256 ${hash.substring(0, 16)}…',
                  style: small.copyWith(fontSize: 7),
                ),
              ),
          ],
        );
      }

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(40, 40, 40, 28),
          footer: footer,
          build: (context) => [
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Text(
                '${l10n.exportPhotos} · ${texts.period(s)}',
                style: const pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: _primary,
                ),
              ),
            ),
            for (var i = 0; i < images.length; i += 2)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 16),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(child: tile(images[i])),
                    pw.SizedBox(width: 16),
                    pw.Expanded(
                      child: i + 1 < images.length
                          ? tile(images[i + 1])
                          : pw.SizedBox(),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }
  }
  return await pdf.save();
}

pw.Widget _valueCell(
  String value,
  String date,
  pw.TextStyle body,
  pw.TextStyle small,
) => pw.Padding(
  padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
  child: pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.end,
    children: [
      pw.Text(value, style: body, textAlign: pw.TextAlign.right),
      pw.Text(date, style: small),
    ],
  ),
);
