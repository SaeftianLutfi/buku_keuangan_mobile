import 'dart:convert';
import 'dart:io';

// import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import '../models/belanja_model.dart';
import '../models/penjualan_model.dart';
import '../models/produk_model.dart';

class BackupController {
  /// Export semua data Hive ke dalam format JSON string
  Future<String> exportAllDataToJson() async {
    final belanjaBox = await Hive.openBox<BelanjaModel>('belanja');
    final penjualanBox = await Hive.openBox<PenjualanModel>('penjualan');
    final produkBox = await Hive.openBox<ProdukModel>('produk');

    final Map<String, dynamic> backupData = {
      'belanja': belanjaBox.values.map((e) => e.toJson()).toList(),
      'penjualan': penjualanBox.values.map((e) => e.toJson()).toList(),
      'produk': produkBox.values.map((e) => e.toJson()).toList(),
    };

    return jsonEncode(backupData);
  }

  /// Simpan hasil export JSON ke file lokal
  Future<void> saveBackupToFile(String filePath) async {
    final jsonData = await exportAllDataToJson();
    final file = File(filePath);
    await file.writeAsString(jsonData);
  }

  /// Import data JSON dan restore ke Hive boxes
  Future<void> importDataFromJson(String jsonString) async {
    final Map<String, dynamic> jsonData = jsonDecode(jsonString);

    final belanjaBox = await Hive.openBox<BelanjaModel>('belanja');
    final penjualanBox = await Hive.openBox<PenjualanModel>('penjualan');
    final produkBox = await Hive.openBox<ProdukModel>('produk');

    // Clear existing data (optional)
    await belanjaBox.clear();
    await penjualanBox.clear();
    await produkBox.clear();

    // Restore produk
    final produkList = jsonData['produk'] as List<dynamic>;
    for (var item in produkList) {
      final model = ProdukModel.fromJson(item);
      await produkBox.add(model);
    }

    // Restore penjualan
    final penjualanList = jsonData['penjualan'] as List<dynamic>;
    for (var item in penjualanList) {
      final model = PenjualanModel.fromJson(item);
      await penjualanBox.add(model);
    }

    // Restore belanja
    final belanjaList = jsonData['belanja'] as List<dynamic>;
    for (var item in belanjaList) {
      final model = BelanjaModel.fromJson(item);
      await belanjaBox.add(model);
    }
  }

  /// Import dari file JSON lokal (misalnya dari file picker)
  Future<void> importFromFile(String filePath) async {
    final file = File(filePath);
    final contents = await file.readAsString();
    await importDataFromJson(contents);
  }
}
