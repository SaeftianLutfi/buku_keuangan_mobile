import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../models/produk_model.dart';
import '../models/penjualan_model.dart';
import '../models/belanja_model.dart';
import '../models/laporan_model.dart';

class ImportService {
  /// Mengimpor data produk dari file JSON
  static Future<void> importProdukFromJson(File file) async {
    final jsonString = await file.readAsString();
    final List<dynamic> dataList = jsonDecode(jsonString);
    final box = Hive.box<ProdukModel>('produk');

    for (var data in dataList) {
      try {
        final produk = ProdukModel.fromJson(data);
        await box.put(produk.idProduk, produk);
      } catch (e) {
        debugPrint('Gagal impor produk: $e');
      }
    }
  }

  /// Mengimpor data penjualan dari file JSON
  static Future<void> importPenjualanFromJson(File file) async {
    final jsonString = await file.readAsString();
    final List<dynamic> dataList = jsonDecode(jsonString);
    final box = Hive.box<PenjualanModel>('penjualan');

    for (var data in dataList) {
      try {
        final penjualan = PenjualanModel.fromJson(data);
        await box.put(penjualan.idPenjualan, penjualan);
      } catch (e) {
        debugPrint('Gagal impor penjualan: $e');
      }
    }
  }

  /// Mengimpor data belanja dari file JSON
  static Future<void> importBelanjaFromJson(File file) async {
    final jsonString = await file.readAsString();
    final List<dynamic> dataList = jsonDecode(jsonString);
    final box = Hive.box<BelanjaModel>('belanja');

    for (var data in dataList) {
      try {
        final belanja = BelanjaModel.fromJson(data);
        await box.put(belanja.idBelanja, belanja);
      } catch (e) {
        debugPrint('Gagal impor belanja: $e');
      }
    }
  }

  /// Mengimpor data laporan dari file JSON
  static Future<void> importLaporanFromJson(File file) async {
    final jsonString = await file.readAsString();
    final List<dynamic> dataList = jsonDecode(jsonString);
    final box = Hive.box<LaporanModel>('laporan');

    for (var data in dataList) {
      try {
        final laporan = LaporanModel.fromJson(data);
        await box.put(laporan.idLaporan, laporan);
      } catch (e) {
        debugPrint('Gagal impor laporan: $e');
      }
    }
  }

  /// Helper untuk memuat file lokal (opsional)
  static Future<File?> loadLocalFile(String filename) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$filename');
    return file.existsSync() ? file : null;
  }
}
