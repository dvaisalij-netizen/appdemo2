import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/models.dart';

class PdfReportResult {
  const PdfReportResult({required this.bytes, required this.filename, this.path});
  final Uint8List bytes;
  final String filename;
  final String? path;
}

class PdfReportService {
  static final NumberFormat _num = NumberFormat('#,##0', 'en_IN');

  static String _pdfMoney(num value) {
    final sign = value < 0 ? '-' : '';
    return '${sign}Rs. ${_num.format(value.abs())}';
  }

  static String _pdfCategory(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.accommodation:
        return 'Accommodation / Rent';
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.transportation:
        return 'Transportation';
      case ExpenseCategory.electricity:
        return 'Electricity';
      case ExpenseCategory.internet:
        return 'Internet';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
    }
  }

  static Future<PdfReportResult> generate({
    required String userName,
    required String userEmail,
    required UserData data,
    required DateTime generatedAt,
  }) async {
    final doc = pw.Document();
    final salary = data.salary;
    final cheapest = data.cheapestCity;
    final bestSavings =
        cheapest == null ? null : salary.monthlyTakeHome - cheapest.totalExpenses;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              gradient: pw.LinearGradient(
                colors: [PdfColor.fromInt(0xFF2563EB), PdfColor.fromInt(0xFF7C3AED)],
              ),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'CostFlow',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Make Smarter Career Moves.',
                      style: const pw.TextStyle(
                        fontSize: 11,
                        color: PdfColors.white,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  DateFormat('dd MMM yyyy').format(generatedAt),
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Financial Report for $userName',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            userEmail,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 14),
          _sectionTitle('Salary Summary'),
          _twoColumnTable([
            ['Monthly gross salary', _pdfMoney(salary.monthlyGross)],
            ['Income tax (${salary.taxPercent.toStringAsFixed(1)}%)', _pdfMoney(salary.monthlyTax)],
            ['PF / retirement (${salary.pfPercent.toStringAsFixed(1)}%)', _pdfMoney(salary.monthlyPf)],
            ['Other deductions', _pdfMoney(salary.otherMonthlyDeductions)],
            ['Monthly take-home', _pdfMoney(salary.monthlyTakeHome)],
            ['Annual gross', _pdfMoney(salary.annualGross)],
            ['Annual take-home', _pdfMoney(salary.annualTakeHome)],
          ]),
          pw.SizedBox(height: 14),
          _sectionTitle('City Expense Comparison'),
          if (data.cities.isEmpty)
            pw.Text('No city profiles were saved in this report.')
          else
            _cityTable(data.cities, salary.monthlyTakeHome),
          if (bestSavings != null && cheapest != null) ...[
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromInt(0xFFEEF2FF),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Text(
                'Most affordable city: ${cheapest.name}. '
                'Estimated monthly savings: ${_pdfMoney(bestSavings)} '
                '(${_pdfMoney(bestSavings * 12)} per year).',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromInt(0xFF3730A3),
                ),
              ),
            ),
          ],
          if (data.cities.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _sectionTitle('Category-wise Expense Breakdown'),
            _categoryTable(data.cities),
          ],
          pw.SizedBox(height: 14),
          _sectionTitle('Job Offers'),
          if (data.offers.isEmpty)
            pw.Text('No job offers were saved in this report.')
          else
            _offerTable(data.offers, salary),
          pw.SizedBox(height: 14),
          _sectionTitle('Budget Insights'),
          ..._insightBullets(data, cheapest),
          pw.SizedBox(height: 18),
          pw.Text(
            'Note: Sample city values and savings are estimates for planning only. '
            'Tax and deduction assumptions are user-entered.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    final bytes = await doc.save();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(generatedAt);
    final filename = 'CostFlow_Report_$timestamp.pdf';
    String? savedPath;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}$filename');
      await file.writeAsBytes(bytes, flush: true);
      savedPath = file.path;
    } catch (_) {
      savedPath = null;
    }
    return PdfReportResult(bytes: bytes, filename: filename, path: savedPath);
  }

  static Future<PdfReportResult> generateAndShare({
    required String userName,
    required String userEmail,
    required UserData data,
  }) async {
    final result = await generate(
      userName: userName,
      userEmail: userEmail,
      data: data,
      generatedAt: DateTime.now(),
    );
    await Printing.sharePdf(bytes: result.bytes, filename: result.filename);
    return result;
  }

  static pw.Widget _sectionTitle(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: PdfColor.fromInt(0xFF4F46E5),
        ),
      ),
    );
  }

  static pw.Widget _twoColumnTable(List<List<String>> rows) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: [
        for (final row in rows)
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(row[0], style: const pw.TextStyle(fontSize: 10)),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  row[1],
                  textAlign: pw.TextAlign.right,
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  static pw.Widget _cityTable(List<CityProfile> cities, double takeHome) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFFEEF2FF)),
          children: [
            _cell('City', bold: true),
            _cell('Expenses', bold: true),
            _cell('Monthly savings', bold: true),
            _cell('Annual savings', bold: true),
          ],
        ),
        for (final city in cities)
          pw.TableRow(
            children: [
              _cell(city.isSample ? '${city.name} (est.)' : city.name),
              _cell(_pdfMoney(city.totalExpenses)),
              _cell(_pdfMoney(takeHome - city.totalExpenses)),
              _cell(_pdfMoney((takeHome - city.totalExpenses) * 12)),
            ],
          ),
      ],
    );
  }

  static pw.Widget _categoryTable(List<CityProfile> cities) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFFEEF2FF)),
          children: [
            _cell('Category', bold: true),
            for (final city in cities) _cell(city.name, bold: true),
          ],
        ),
        for (final category in ExpenseCategory.values)
          pw.TableRow(
            children: [
              _cell(_pdfCategory(category)),
              for (final city in cities)
                _cell(_pdfMoney(city.expenseFor(category))),
            ],
          ),
      ],
    );
  }

  static pw.Widget _offerTable(List<JobOffer> offers, SalaryProfile salary) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFFEEF2FF)),
          children: [
            _cell('Company', bold: true),
            _cell('Role', bold: true),
            _cell('Monthly gross', bold: true),
            _cell('Est. take-home', bold: true),
            _cell('Annual take-home', bold: true),
          ],
        ),
        for (final offer in offers)
          pw.TableRow(
            children: [
              _cell(offer.company),
              _cell(offer.role),
              _cell(_pdfMoney(offer.monthlySalary)),
              _cell(_pdfMoney(offer.monthlyTakeHome(salary))),
              _cell(_pdfMoney(offer.annualTakeHome(salary))),
            ],
          ),
      ],
    );
  }

  static pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static List<pw.Widget> _insightBullets(
    UserData data,
    CityProfile? cheapest,
  ) {
    final bullets = <String>[];
    final salary = data.salary;
    if (cheapest != null) {
      final total = cheapest.totalExpenses;
      if (total > 0) {
        final top = ExpenseCategory.values.reduce(
          (a, b) => cheapest.expenseFor(a) >= cheapest.expenseFor(b) ? a : b,
        );
        final share = cheapest.expenseFor(top) / total * 100;
        bullets.add(
          '${cheapest.name}: largest expense is ${_pdfCategory(top)} '
          '(${share.toStringAsFixed(1)}% of monthly costs).',
        );
        final savings = salary.monthlyTakeHome - total;
        final rate = salary.monthlyTakeHome > 0
            ? savings / salary.monthlyTakeHome * 100
            : 0.0;
        bullets.add(
          'Estimated savings in ${cheapest.name}: ${_pdfMoney(savings)} per month '
          '(${rate.toStringAsFixed(1)}% of take-home pay).',
        );
        if (rate < 20) {
          bullets.add(
            'Aim for a savings rate of at least 20% by trimming the largest '
            'or most flexible expense category.',
          );
        } else {
          bullets.add(
            'Your estimated savings rate is healthy. Keep tracking actual '
            'costs after relocating to refine this estimate.',
          );
        }
      }
    } else {
      bullets.add(
        'Add city expense profiles to receive personalised budgeting insights.',
      );
    }
    if (data.offers.isNotEmpty) {
      bullets.add(
        'Compare take-home pay across ${data.offers.length} job offer(s) '
        'before accepting an offer in a new city.',
      );
    }
    return bullets
        .map(
          (text) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('•  ', style: const pw.TextStyle(fontSize: 10)),
                pw.Expanded(
                  child: pw.Text(text, style: const pw.TextStyle(fontSize: 10)),
                ),
              ],
            ),
          ),
        )
        .toList();
  }
}
