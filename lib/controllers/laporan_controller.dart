import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/penjualan_model.dart';
import '../models/belanja_model.dart';
import '../models/produk_model.dart';
import '../models/laporan_model.dart';

class LaporanController extends ChangeNotifier {
  late Box<PenjualanModel> penjualanBox;
  late Box<BelanjaModel> belanjaBox;
  late Box<ProdukModel> produkBox;
  late Box<LaporanModel> laporanBox;

  List<Map<String, dynamic>> _laporanData = [];
  List<Map<String, dynamic>> get laporanData => _laporanData;

  // 🔥 Data agregasi per produk untuk pie chart
  Map<int, int> _produkTerjual = {};
  Map<int, int> get produkTerjual => _produkTerjual;

  double totalPenjualan = 0;
  double totalBelanja = 0;
  double totalKeuntungan = 0;

  String _filterType = 'Hari';
  DateTime _selectedDate = DateTime.now();

  // Getter publik
  String get filterType => _filterType;
  DateTime get selectedDate => _selectedDate;

  LaporanController() {
    penjualanBox = Hive.box<PenjualanModel>('penjualanBox');
    belanjaBox = Hive.box<BelanjaModel>('belanjaBox');
    produkBox = Hive.box<ProdukModel>('produkBox');
    laporanBox = Hive.box<LaporanModel>('laporanBox');

    // Auto-generate laporan kalau ada perubahan data
    penjualanBox.watch().listen((_) => generateLaporan());
    belanjaBox.watch().listen((_) => generateLaporan());
    produkBox.watch().listen((_) => generateLaporan());

    generateLaporan();
  }

  /// Ganti filter laporan (Hari, Minggu, Bulan)
  void setFilter(String filter) {
    _filterType = filter;
    generateLaporan();
  }

  /// Ganti tanggal laporan
  void setDate(DateTime date) {
    _selectedDate = date;
    generateLaporan();
  }

  /// Get Produk By Id
  String getNamaProdukById(int idProduk) {
    try {
      final produk = produkBox.values.firstWhere(
        (p) => p.idProduk == idProduk,
        orElse: () => ProdukModel(
          idProduk: idProduk,
          namaProduk: "Tidak Diketahui",
          harga: 0,
          fee: 0,
          tanggalInput: DateTime.now(),
        ),
      );
      return produk.namaProduk;
    } catch (e) {
      return "Tidak Diketahui";
    }
  }

  /// Generate laporan dari Hive (Penjualan & Belanja)
  void generateLaporan() {
    List<Map<String, dynamic>> laporan = [];
    Map<int, int> produkMap = {}; // idProduk → total jumlah terjual

    totalPenjualan = 0;
    totalBelanja = 0;
    totalKeuntungan = 0;

    DateTime startDate;
    DateTime endDate;

    if (_filterType == 'Hari') {
      startDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
      endDate = startDate.add(const Duration(days: 1));
    } else if (_filterType == 'Minggu') {
      startDate = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
      endDate = startDate.add(const Duration(days: 7));
    } else {
      startDate = DateTime(_selectedDate.year, _selectedDate.month, 1);
      endDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
    }

    // Ambil data penjualan
    for (var p in penjualanBox.values) {
      if (p.tanggalPenjualan.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
          p.tanggalPenjualan.isBefore(endDate)) {
        laporan.add({
          'tanggal': p.tanggalPenjualan,
          'tipe': 'Penjualan',
          'deskripsi': 'Penjualan Produk',
          'jumlah': p.totalHarga,
          'idProduk': p.idProduk,
        });
        totalPenjualan += p.totalHarga;

        // 🔥 Akumulasi jumlah per produk
        produkMap[p.idProduk] = (produkMap[p.idProduk] ?? 0) + p.jumlah;
      }
    }

    // Ambil data belanja
    for (var b in belanjaBox.values) {
      if (b.tanggalBelanja.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
          b.tanggalBelanja.isBefore(endDate)) {
        laporan.add({
          'tanggal': b.tanggalBelanja,
          'tipe': 'Belanja',
          'deskripsi': 'Belanja Produk',
          'jumlah': b.totalBiaya,
        });
        totalBelanja += b.totalBiaya;
      }
    }

    // Hitung keuntungan
    totalKeuntungan = totalPenjualan - totalBelanja;

    // Urutkan berdasarkan tanggal
    laporan.sort((a, b) => a['tanggal'].compareTo(b['tanggal']));

    _laporanData = laporan;
    _produkTerjual = produkMap; // simpan produk terjual untuk pie chart
    notifyListeners();
  }

  // ✅ Update laporan ketika ada transaksi penjualan
  Future<void> tambahDariPenjualan(PenjualanModel data) async {
    final laporan = LaporanModel(
      idLaporan: DateTime.now().millisecondsSinceEpoch,
      tanggal: data.tanggalPenjualan,
      keterangan: "Penjualan produk ID ${data.idProduk} sebanyak ${data.jumlah}",
      totalPendapatan: data.totalHarga,
      totalBiaya: 0,
      keuntungan: data.totalHarga,
      sumber: "Penjualan",
    );
    await laporanBox.add(laporan);
    generateLaporan();
  }

  // ✅ Update laporan ketika ada transaksi belanja
  Future<void> tambahDariBelanja(BelanjaModel data) async {
    final laporan = LaporanModel(
      idLaporan: DateTime.now().millisecondsSinceEpoch,
      tanggal: data.tanggalBelanja,
      keterangan: "Belanja produk (${data.keterangan})",
      totalPendapatan: 0,
      totalBiaya: data.totalBiaya,
      keuntungan: -data.totalBiaya,
      sumber: "Belanja",
    );
    await laporanBox.add(laporan);
    generateLaporan();
  }

  // ✅ Update laporan ketika ada produk baru
  Future<void> tambahDariProduk(ProdukModel data) async {
    final laporan = LaporanModel(
      idLaporan: DateTime.now().millisecondsSinceEpoch,
      tanggal: data.tanggalInput,
      keterangan: "Tambah produk ${data.namaProduk}",
      totalPendapatan: 0,
      totalBiaya: 0,
      keuntungan: 0,
      sumber: "Produk",
    );
    await laporanBox.add(laporan);
    generateLaporan();
  }
}
