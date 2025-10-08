import 'package:buku_penjualan/models/laporan_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/produk_model.dart';
import '../models/penjualan_model.dart';
import '../models/belanja_model.dart';

class HiveInitializer {
  static Future<void> init() async {
    // Inisialisasi Hive
    await Hive.initFlutter();

    // Registrasi adapter model
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ProdukModelAdapter());     // ID 0
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(PenjualanModelAdapter());  // ID 1
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(BelanjaModelAdapter());    // ID 2
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(LaporanModelAdapter());    // ID 3
    }

    // Buka semua box yang dibutuhkan
    await Hive.openBox<ProdukModel>('produkBox');
    await Hive.openBox<PenjualanModel>('penjualanBox');
    await Hive.openBox<BelanjaModel>('belanjaBox');
    await Hive.openBox<LaporanModel>('laporanBox');
  }
}
