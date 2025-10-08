import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/penjualan_model.dart';
import 'laporan_controller.dart'; // 🔥 import laporan controller

class PenjualanController extends ChangeNotifier {
  late Box<PenjualanModel> _penjualanBox;
  final LaporanController laporanController = LaporanController(); // 🔥 instance laporan

  List<PenjualanModel> get semuaPenjualan => _penjualanBox.values.toList();

  Future<void> init() async {
    _penjualanBox = await Hive.openBox<PenjualanModel>('penjualan');
    notifyListeners();
  }

  Future<void> tambahPenjualan(PenjualanModel penjualan) async {
    await _penjualanBox.put(penjualan.idPenjualan, penjualan);

    // 🔥 otomatis masuk laporan
    await laporanController.tambahDariPenjualan(penjualan);

    notifyListeners();
  }

  Future<void> hapusPenjualan(int idPenjualan) async {
    await _penjualanBox.delete(idPenjualan);
    notifyListeners();
  }

  Future<void> updatePenjualan(PenjualanModel penjualan) async {
    await _penjualanBox.put(penjualan.idPenjualan, penjualan);
    notifyListeners();
  }

  PenjualanModel? getPenjualanById(int idPenjualan) {
    return _penjualanBox.get(idPenjualan);
  }

  List<PenjualanModel> getPenjualanHariIni() {
    final now = DateTime.now();
    return semuaPenjualan.where((p) =>
        p.tanggalPenjualan.year == now.year &&
        p.tanggalPenjualan.month == now.month &&
        p.tanggalPenjualan.day == now.day).toList();
  }

  List<PenjualanModel> getPenjualanMingguIni() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    return semuaPenjualan.where((p) =>
        p.tanggalPenjualan.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
        p.tanggalPenjualan.isBefore(endOfWeek.add(const Duration(days: 1)))).toList();
  }

  List<PenjualanModel> getPenjualanBulanIni() {
    final now = DateTime.now();
    return semuaPenjualan.where((p) =>
        p.tanggalPenjualan.year == now.year &&
        p.tanggalPenjualan.month == now.month).toList();
  }

  List<PenjualanModel> getPenjualanTahunIni() {
    final now = DateTime.now();
    return semuaPenjualan.where((p) => p.tanggalPenjualan.year == now.year).toList();
  }

  List<PenjualanModel> getPenjualanRealtime({required Duration rentang}) {
    final batas = DateTime.now().subtract(rentang);
    return semuaPenjualan.where((p) => p.tanggalPenjualan.isAfter(batas)).toList();
  }

  int totalPenjualan(List<PenjualanModel> daftar) {
    return daftar.fold(0, (total, p) => total + p.totalHarga);
  }

  void refresh() {
    notifyListeners();
  }
}
