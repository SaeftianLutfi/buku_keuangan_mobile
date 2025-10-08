import 'dart:io';
import 'package:csv/csv.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/penjualan_model.dart';
import '../models/produk_model.dart';
import '../models/belanja_model.dart';
import '../models/laporan_model.dart';

class BackupService {
  /// Cari lokasi simpan file
  static Future<String> _getFilePath(String filename) async {
    // ✅ Android 11+ (API 30 ke atas) → MANAGE_EXTERNAL_STORAGE
    if (await Permission.manageExternalStorage.isDenied) {
      await Permission.manageExternalStorage.request();
    }

    // ✅ Android 10 ke bawah → STORAGE biasa
    if (await Permission.storage.isDenied) {
      await Permission.storage.request();
    }

    // 📂 Kalau izin ditolak permanen → arahkan ke setting
    if (await Permission.manageExternalStorage.isPermanentlyDenied ||
        await Permission.storage.isPermanentlyDenied) {
      await openAppSettings();
    }

    // 📂 Coba pakai Download folder (umum untuk user)
    Directory downloadDir = Directory("/storage/emulated/0/Download");
    if (await downloadDir.exists()) {
      return "${downloadDir.path}/$filename";
    }

    // 📂 Kalau gagal, fallback ke internal app folder
    final dir = await getApplicationDocumentsDirectory();
    return "${dir.path}/$filename";
  }

  /// Backup produk
  static Future<String> backupProduk(Box<ProdukModel> box) async {
    List<List<dynamic>> rows = [
      ["ID Produk", "Nama Produk", "Harga", "Fee", "Tanggal Input"],
    ];

    for (var item in box.values) {
      rows.add([
        item.idProduk,
        item.namaProduk,
        item.harga,
        item.fee,
        item.tanggalInput.toIso8601String(),
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    String path = await _getFilePath("produk_backup.csv");
    await File(path).writeAsString(csv);
    return path;
  }

  /// Backup penjualan
  static Future<String> backupPenjualan(Box<PenjualanModel> box) async {
    List<List<dynamic>> rows = [
      [
        "ID Penjualan",
        "ID Produk",
        "Jumlah",
        "Total Harga",
        "Pembayaran",
        "Metode Pembayaran",
        "Kembalian",
        "Tanggal Penjualan"
      ],
    ];

    for (var item in box.values) {
      rows.add([
        item.idPenjualan,
        item.idProduk,
        item.jumlah,
        item.totalHarga,
        item.pembayaran,
        item.metodePembayaran,
        item.kembalian,
        item.tanggalPenjualan.toIso8601String(),
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    String path = await _getFilePath("penjualan_backup.csv");
    await File(path).writeAsString(csv);
    return path;
  }

  /// Backup belanja
  static Future<String> backupBelanja(Box<BelanjaModel> box) async {
    List<List<dynamic>> rows = [
      [
        "ID Belanja",
        "ID Penjualan",
        "Keterangan",
        "Total Biaya",
        "Dana",
        "Keuntungan",
        "Tanggal Belanja"
      ],
    ];

    for (var item in box.values) {
      rows.add([
        item.idBelanja,
        item.idPenjualan,
        item.keterangan,
        item.totalBiaya,
        item.dana,
        item.keuntungan,
        item.tanggalBelanja.toIso8601String(),
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    String path = await _getFilePath("belanja_backup.csv");
    await File(path).writeAsString(csv);
    return path;
  }

  /// Backup laporan
  static Future<String> backupLaporan(Box<LaporanModel> box) async {
    List<List<dynamic>> rows = [
      [
        "ID Laporan",
        "Tanggal",
        "Keterangan",
        "Total Pendapatan",
        "Total Biaya",
        "Keuntungan",
        "Sumber"
      ],
    ];

    for (var item in box.values) {
      rows.add([
        item.idLaporan,
        item.tanggal.toIso8601String(),
        item.keterangan,
        item.totalPendapatan,
        item.totalBiaya,
        item.keuntungan,
        item.sumber,
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    String path = await _getFilePath("laporan_backup.csv");
    await File(path).writeAsString(csv);
    return path;
  }

  /// Backup semua data
  static Future<Map<String, String>> backupAll({
    required Box<ProdukModel> produkBox,
    required Box<PenjualanModel> penjualanBox,
    required Box<BelanjaModel> belanjaBox,
    required Box<LaporanModel> laporanBox,
  }) async {
    String produkPath = await backupProduk(produkBox);
    String penjualanPath = await backupPenjualan(penjualanBox);
    String belanjaPath = await backupBelanja(belanjaBox);
    String laporanPath = await backupLaporan(laporanBox);

    return {
      "produkBox": produkPath,
      "penjualanBox": penjualanPath,
      "belanjaBox": belanjaPath,
      "laporanBox": laporanPath,
    };
  }
}
