import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

import '../controllers/backup_controller.dart';

class ExportService {
  final BackupController _backupController = BackupController();

  /// Export data menjadi file CSV
  Future<File> exportToCSV(String fileName) async {
    final jsonString = await _backupController.exportAllDataToJson();
    final Map<String, dynamic> data = jsonDecode(jsonString);

    final List<List<dynamic>> csvData = [
      ['Tipe', 'Tanggal', 'Nama', 'Jumlah', 'Harga', 'Total']
    ];

    for (var item in data['penjualan']) {
      csvData.add([
        'Penjualan',
        item['tanggal'],
        item['namaProduk'],
        item['jumlah'],
        item['harga'],
        item['total']
      ]);
    }

    for (var item in data['belanja']) {
      csvData.add([
        'Belanja',
        item['tanggal'],
        item['namaProduk'],
        item['jumlah'],
        item['harga'],
        item['total']
      ]);
    }

    final dir = await getExternalStorageDirectory();
    final file = File('${dir!.path}/$fileName.csv');
    final csvString = const ListToCsvConverter().convert(csvData);
    await file.writeAsString(csvString);
    return file;
  }

  /// Export data menjadi file PDF
  Future<File> exportToPDF(String fileName) async {
    final jsonString = await _backupController.exportAllDataToJson();
    final Map<String, dynamic> data = jsonDecode(jsonString);

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) {
          return [
            pw.Header(level: 0, child: pw.Text('Laporan Penjualan & Belanja')),
            pw.Text('Data Penjualan'),
            _buildTable(data['penjualan']),
            pw.SizedBox(height: 20),
            pw.Text('Data Belanja'),
            _buildTable(data['belanja']),
          ];
        },
      ),
    );

    final dir = await getExternalStorageDirectory();
    final file = File('${dir!.path}/$fileName.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  /// Membuat tabel PDF
  pw.Widget _buildTable(List<dynamic> data) {
    return pw.TableHelper.fromTextArray(
      headers: ['Tanggal', 'Produk', 'Jumlah', 'Harga', 'Total'],
      data: data.map((item) {
        return [
          item['tanggal'],
          item['namaProduk'],
          item['jumlah'].toString(),
          item['harga'].toString(),
          item['total'].toString(),
        ];
      }).toList(),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      cellAlignment: pw.Alignment.centerLeft,
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
    );
  }
}
