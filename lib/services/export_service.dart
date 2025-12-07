import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;
import 'package:budgeting_app/providers/budget_provider.dart';

// Conditional import for web download functionality
import 'dart:html' as html show AnchorElement, Blob, Url;

class ExportService {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  final DateFormat _longDateFormat = DateFormat('MMMM dd, yyyy');
  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  
  // Cache for the Unicode font
  pw.Font? _unicodeFont;
  
  // Load Unicode-compatible font
  // Uses a workaround: Instead of Helvetica (no Unicode), we'll use a font that supports Unicode better
  // For full Unicode support, add a TTF font file to assets/fonts/ and uncomment the code below
  Future<pw.Font> _loadUnicodeFont() async {
    if (_unicodeFont != null) return _unicodeFont!;
    
    try {
      // Option 1: Load a custom Unicode font from assets (RECOMMENDED)
      // To enable this:
      // 1. Download Noto Sans from https://fonts.google.com/noto
      // 2. Place NotoSans-Regular.ttf in assets/fonts/
      // 3. Add to pubspec.yaml assets: - assets/fonts/
      // 4. Uncomment the following lines:
      /*
      final fontData = await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
      _unicodeFont = pw.Font.ttf(fontData);
      return _unicodeFont!;
      */
      
      // Option 2: Use a built-in font with better Unicode support
      // Times-Roman and Courier have better Unicode support than Helvetica
      // but still limited. This is a temporary workaround.
      _unicodeFont = pw.Font.times(); // Times-Roman has better Unicode support
      return _unicodeFont!;
    } catch (e) {
      // Final fallback - use Times which is better than Helvetica for Unicode
      _unicodeFont = pw.Font.times();
      return _unicodeFont!;
    }
  }

  // Export transactions to CSV
  Future<String> exportTransactionsToCSV(
    List<budget_transaction.Transaction> transactions, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final filtered = _filterByDateRange(transactions, startDate, endDate);
    
    final csvData = [
      ['Date', 'Title', 'Type', 'Category', 'Amount', 'Note'], // Header
      ...filtered.map((t) => [
        _dateFormat.format(t.date),
        t.title,
        t.type == budget_transaction.TransactionType.income ? 'Income' : 'Expense',
        budget_transaction.Transaction.getCategoryName(t.category),
        t.amount.toStringAsFixed(2),
        t.note ?? '',
      ]),
    ];

    final csvString = const ListToCsvConverter().convert(csvData);
    return csvString;
  }

  // Save CSV to file and share
  Future<void> exportAndShareCSV(
    List<budget_transaction.Transaction> transactions, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final csvContent = await exportTransactionsToCSV(transactions, startDate: startDate, endDate: endDate);
    
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'transactions_$timestamp.csv';
    final csvBytes = Uint8List.fromList(csvContent.codeUnits);
    
    if (kIsWeb) {
      // Web: Trigger browser download
      final blob = html.Blob([csvBytes], 'text/csv');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', fileName)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      // Mobile: Use share functionality
      final xFile = XFile.fromData(
        csvBytes,
        mimeType: 'text/csv',
        name: fileName,
      );
      await Share.shareXFiles([xFile], text: 'Transaction Export');
    }
  }

  // Export transactions to PDF
  Future<Uint8List> exportTransactionsToPDF(
    List<budget_transaction.Transaction> transactions,
    BudgetProvider budgetProvider, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final filtered = _filterByDateRange(transactions, startDate, endDate);
    final income = filtered
        .where((t) => t.type == budget_transaction.TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    final expenses = filtered
        .where((t) => t.type == budget_transaction.TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    // Calculate category breakdown
    final categoryBreakdown = <budget_transaction.TransactionCategory, double>{};
    for (var transaction in filtered.where((t) => t.type == budget_transaction.TransactionType.expense)) {
      categoryBreakdown[transaction.category] = 
          (categoryBreakdown[transaction.category] ?? 0.0) + transaction.amount;
    }
    
    // Load Unicode-compatible font
    final font = await _loadUnicodeFont();
    
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        theme: pw.ThemeData.withFont(
          base: font,
        ),
        build: (context) => [
          // Header
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Transaction Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                if (startDate != null || endDate != null)
                  pw.Text(
                    'Period: ${startDate != null ? _longDateFormat.format(startDate) : "Start"} - ${endDate != null ? _longDateFormat.format(endDate) : "End"}',
                    style: pw.TextStyle(fontSize: 12),
                  ),
                pw.Text(
                  'Generated: ${_longDateFormat.format(DateTime.now())}',
                  style: pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          
          pw.SizedBox(height: 20),
          
          // Summary Cards
          pw.Row(
            children: [
              _buildSummaryCard('Total Income', income, PdfColors.green),
              pw.SizedBox(width: 10),
              _buildSummaryCard('Total Expenses', expenses, PdfColors.red),
              pw.SizedBox(width: 10),
              _buildSummaryCard('Balance', income - expenses, PdfColors.blue),
            ],
          ),
          
          pw.SizedBox(height: 30),
          
          // Category Breakdown (if expenses exist)
          if (categoryBreakdown.isNotEmpty) ...[
            pw.Text(
              'Expense Breakdown by Category',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              children: [
                // Header row
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildTableCell('Category', isHeader: true),
                    _buildTableCell('Amount', isHeader: true),
                    _buildTableCell('Percentage', isHeader: true),
                  ],
                ),
                // Data rows
                ...categoryBreakdown.entries.map((entry) {
                  final percentage = expenses > 0 ? (entry.value / expenses) * 100 : 0.0;
                  return pw.TableRow(
                    children: [
                      _buildTableCell(
                        budget_transaction.Transaction.getCategoryName(entry.key),
                      ),
                      _buildTableCell(_currencyFormat.format(entry.value)),
                      _buildTableCell('${percentage.toStringAsFixed(1)}%'),
                    ],
                  );
                }),
              ],
            ),
            pw.SizedBox(height: 30),
          ],
          
          // Transaction Table
          pw.Text(
            'Transaction Details',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _buildTableCell('Date', isHeader: true),
                  _buildTableCell('Title', isHeader: true),
                  _buildTableCell('Type', isHeader: true),
                  _buildTableCell('Category', isHeader: true),
                  _buildTableCell('Amount', isHeader: true),
                ],
              ),
              // Data rows
              ...filtered.map((t) => pw.TableRow(
                children: [
                  _buildTableCell(_dateFormat.format(t.date)),
                  _buildTableCell(t.title),
                  _buildTableCell(
                    t.type == budget_transaction.TransactionType.income 
                        ? 'Income' 
                        : 'Expense',
                  ),
                  _buildTableCell(
                    budget_transaction.Transaction.getCategoryName(t.category),
                  ),
                  _buildTableCell(_currencyFormat.format(t.amount)),
                ],
              )),
            ],
          ),
        ],
      ),
    );

    return pdf.save();
  }

  // Save PDF and share
  Future<void> exportAndSharePDF(
    List<budget_transaction.Transaction> transactions,
    BudgetProvider budgetProvider, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final pdfBytes = await exportTransactionsToPDF(
      transactions,
      budgetProvider,
      startDate: startDate,
      endDate: endDate,
    );
    
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'transaction_report_$timestamp.pdf';
    
    if (kIsWeb) {
      // Web: Trigger browser download
      final blob = html.Blob([pdfBytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', fileName)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      // Mobile: Use share functionality
      final xFile = XFile.fromData(
        pdfBytes,
        mimeType: 'application/pdf',
        name: fileName,
      );
      await Share.shareXFiles([xFile], text: 'Transaction Report');
    }
  }

  // Preview PDF (for printing/viewing)
  Future<void> previewPDF(
    List<budget_transaction.Transaction> transactions,
    BudgetProvider budgetProvider, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Use printing package to preview/print
    // Note: This requires the printing package to be properly configured
    // For now, we'll just share it
    await exportAndSharePDF(
      transactions,
      budgetProvider,
      startDate: startDate,
      endDate: endDate,
    );
  }

  // Helper methods
  List<budget_transaction.Transaction> _filterByDateRange(
    List<budget_transaction.Transaction> transactions,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    if (startDate == null && endDate == null) return transactions;
    
    return transactions.where((t) {
      if (startDate != null && 
          t.date.isBefore(DateTime(startDate.year, startDate.month, startDate.day))) {
        return false;
      }
      if (endDate != null && 
          t.date.isAfter(DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59))) {
        return false;
      }
      return true;
    }).toList();
  }

  pw.Widget _buildSummaryCard(String label, double amount, PdfColor color) {
    // Use a light gray background with colored border
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(15),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey100,
          border: pw.Border.all(color: color, width: 2),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label, style: pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 5),
            pw.Text(
              _currencyFormat.format(amount),
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}

