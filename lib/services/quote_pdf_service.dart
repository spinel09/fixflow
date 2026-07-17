import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

import '../models/repair.dart';

class QuotePdfService {
  static Future<Uint8List> build(Repair repair) async {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    final document = pw.Document(
      title: 'Devis ${repair.id}',
      author: 'FixFlow Demo',
    );
    final money = NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR');
    final date = DateFormat('dd/MM/yyyy');

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(42),
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'FIXFLOW',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.Text('Atelier de réparation - Démonstration'),
                  pw.Text('74200 Thonon-les-Bains'),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'DEVIS',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(repair.id),
                  pw.Text('Émis le ${date.format(DateTime.now())}'),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 34),
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: _section('CLIENT', [
                    repair.customer,
                    repair.phone,
                    repair.email,
                  ]),
                ),
                pw.Expanded(
                  child: _section('APPAREIL', [
                    repair.device,
                    'S/N : ${repair.serialNumber}',
                    repair.issue,
                  ]),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 28),
          pw.Text(
            'Détail du devis',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: ['Désignation', 'Quantité', 'Prix'],
            data: [
              ['Pièces et composants HT', '1', money.format(repair.partsCost)],
              [
                "Main-d'oeuvre et diagnostic HT",
                '1',
                money.format(repair.laborCost),
              ],
            ],
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
            ),
            cellPadding: const pw.EdgeInsets.all(10),
          ),
          pw.SizedBox(height: 18),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.SizedBox(
              width: 220,
              child: pw.Column(
                children: [
                  _totalLine('Sous-total HT', money.format(repair.subtotal)),
                  pw.SizedBox(height: 6),
                  _totalLine(
                    'TVA ${(repair.vatRate * 100).toStringAsFixed(0)} %',
                    money.format(repair.vatAmount),
                  ),
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 220,
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.blue800, width: 1.5),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL TTC',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    money.format(repair.total),
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 30),
          pw.Text(
            'Diagnostic',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            repair.diagnosis.isEmpty
                ? 'Diagnostic à compléter.'
                : repair.diagnosis,
          ),
          pw.Spacer(),
          pw.Divider(),
          pw.Text(
            'Document fictif généré par FixFlow à des fins de démonstration. Il ne constitue pas une facture réelle.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ),
    );
    return document.save();
  }

  static pw.Widget _section(String title, List<String> lines) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.blue800,
        ),
      ),
      pw.SizedBox(height: 6),
      ...lines.where((line) => line.isNotEmpty).map(pw.Text.new),
    ],
  );

  static pw.Widget _totalLine(String label, String value) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [pw.Text(label), pw.Text(value)],
  );

  static Future<void> printQuote(Repair repair) async {
    await Printing.layoutPdf(
      name: 'devis-${repair.id}.pdf',
      onLayout: (_) => build(repair),
    );
  }
}
