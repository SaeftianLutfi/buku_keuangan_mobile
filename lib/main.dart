// import 'package:buku_penjualan/hive_initializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // ⬅ Tambahkan ini
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'models/produk_model.dart';
import 'models/belanja_model.dart';
import 'models/penjualan_model.dart';
import 'models/laporan_model.dart';
import 'screens/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Register Adapter (cek dulu agar tidak double register)
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ProdukModelAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(PenjualanModelAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(BelanjaModelAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(LaporanModelAdapter());
  }

  // Open Boxes (pastikan hanya buka sekali)
  if (!Hive.isBoxOpen('produkBox')) {
    await Hive.openBox<ProdukModel>('produkBox');
  }
  if (!Hive.isBoxOpen('penjualanBox')) {
    await Hive.openBox<PenjualanModel>('penjualanBox');
  }
  if (!Hive.isBoxOpen('belanjaBox')) {
    await Hive.openBox<BelanjaModel>('belanjaBox');
  }
  if (!Hive.isBoxOpen('laporanBox')) {
    await Hive.openBox<LaporanModel>('laporanBox');
  }

  // Inisialisasi format tanggal lokal Indonesia
  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi UMKM',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const DashboardScreen(),

      // ⬇ Tambahkan ini supaya DatePicker dan format lokal bisa jalan
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('id', 'ID'), // Bahasa Indonesia
      ],
    );
  }
}
