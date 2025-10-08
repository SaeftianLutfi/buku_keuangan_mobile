import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/produk_model.dart';
import 'laporan_controller.dart'; // tambahkan import ini

class ProdukController extends ChangeNotifier {
  static const String _boxName = 'produkBox';
  late Box<ProdukModel> _produkBox;

  final laporanController = LaporanController(); // inisialisasi laporan

  List<ProdukModel> _produkList = [];

  List<ProdukModel> get produkList => _produkList;

  Future<void> init() async {
    _produkBox = await Hive.openBox<ProdukModel>(_boxName);
    _produkList = _produkBox.values.toList();
    notifyListeners();
  }

  Future<void> tambahProduk(ProdukModel produk) async {
    await _produkBox.put(produk.idProduk, produk);
    _produkList = _produkBox.values.toList();
    notifyListeners();

    // otomatis masuk ke laporan
    await laporanController.tambahDariProduk(produk);
  }

  Future<void> hapusProduk(int idProduk) async {
    await _produkBox.delete(idProduk);
    _produkList = _produkBox.values.toList();
    notifyListeners();
  }

  Future<void> updateProduk(ProdukModel produk) async {
    await _produkBox.put(produk.idProduk, produk);
    _produkList = _produkBox.values.toList();
    notifyListeners();
  }

  ProdukModel? getProdukById(int idProduk) {
    return _produkBox.get(idProduk);
  }

  // Backup semua data ke format JSON
  List<Map<String, dynamic>> exportToJson() {
    return _produkBox.values.map((e) => e.toJson()).toList();
  }

  // Restore dari JSON
  Future<void> importFromJson(List<dynamic> jsonList) async {
    for (var item in jsonList) {
      final produk = ProdukModel.fromJson(Map<String, dynamic>.from(item));
      await _produkBox.put(produk.idProduk, produk);
    }
    _produkList = _produkBox.values.toList();
    notifyListeners();
  }

  // Clear semua data
  Future<void> clearAll() async {
    await _produkBox.clear();
    _produkList.clear();
    notifyListeners();
  }
}
