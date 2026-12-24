import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/equipment.dart';

String reportDate(DateTime time) {
  String two(int i) => i.toString().padLeft(2, '0');
  return '${two(time.day)}/${two(time.month)}/${time.year} à ${two(time.hour)}:${two(time.minute)}';
}

Future<Uint8List> availabilityPdf(List<Equipment> items, DateTime date) async {
  final logo = await rootBundle.load('assets/images/itstock_logo.png');
  final font = await rootBundle.load('assets/fonts/roboto-regular.ttf');
  return compute(_render, (items, date, logo, font));
}

Future<Uint8List> _render(
  (List<Equipment>, DateTime, ByteData, ByteData) data,
) async {
  final (items, date, logo, font) = data;
  final doc = pw.Document(
    title: 'ENIAD Berkane - Équipements disponibles',
    author: 'ITStock',
  );
  final face = pw.Font.ttf(font);
  final image = pw.MemoryImage(
    logo.buffer.asUint8List(logo.offsetInBytes, logo.lengthInBytes),
  );
  const navy = PdfColor.fromInt(0xff27285b);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      theme: pw.ThemeData.withFont(base: face, bold: face),
      header: (_) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 20),
        child: pw.Row(
          children: [
            pw.Image(image, width: 120, height: 90, fit: pw.BoxFit.contain),
            pw.SizedBox(width: 20),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ENIAD BERKANE    /    ITStock',
                    style: const pw.TextStyle(fontSize: 11, color: navy),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    'Équipements disponibles',
                    style: const pw.TextStyle(fontSize: 22, color: navy),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    'Édition du ${reportDate(date)}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      footer: (ctx) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 12),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Total disponible : ${items.length}'),
            pw.Text('Page ${ctx.pageNumber} / ${ctx.pagesCount}'),
          ],
        ),
      ),
      build: (_) => [
        if (items.isEmpty)
          pw.Text('Aucun équipement disponible.')
        else
          pw.TableHelper.fromTextArray(
            headers: const ['Référence', 'Équipement', 'Catégorie', 'État'],
            data: [
              for (final e in items)
                [e.reference, e.name, e.category, e.condition],
            ],
            columnWidths: const {
              0: pw.FlexColumnWidth(1.4),
              1: pw.FlexColumnWidth(2.4),
              2: pw.FlexColumnWidth(1.4),
              3: pw.FlexColumnWidth(1.1),
            },
            border: null,
            headerDecoration: const pw.BoxDecoration(color: navy),
            headerStyle: const pw.TextStyle(
              fontSize: 11,
              color: PdfColors.white,
            ),
            oddRowDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xfff2f3fc),
            ),
            cellPadding: const pw.EdgeInsets.all(7),
            cellAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 10),
          ),
      ],
    ),
  );
  return doc.save();
}
