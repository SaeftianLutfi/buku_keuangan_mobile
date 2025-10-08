import 'package:hive/hive.dart';
import '../models/belanja_model.dart';
import 'laporan_controller.dart'; // tambahkan import ini

class BelanjaController {
  final String _boxName = 'belanjaBox';
  final laporanController = LaporanController(); // inisialisasi laporan

  // ✅ Tambah belanja & otomatis masuk laporan
  Future<void> tambahBelanja(BelanjaModel belanja) async {
    final box = await Hive.openBox<BelanjaModel>(_boxName);
    await box.put(belanja.idBelanja, belanja);

    // otomatis masuk ke laporan
    await laporanController.tambahDariBelanja(belanja);
  }

  Future<List<BelanjaModel>> getAllBelanja() async {
    final box = await Hive.openBox<BelanjaModel>(_boxName);
    return box.values.toList();
  }

  Future<BelanjaModel?> getBelanjaById(int idBelanja) async {
    final box = await Hive.openBox<BelanjaModel>(_boxName);
    return box.get(idBelanja);
  }

  Future<void> updateBelanja(BelanjaModel belanja) async {
    final box = await Hive.openBox<BelanjaModel>(_boxName);
    await box.put(belanja.idBelanja, belanja);
  }

  Future<void> deleteBelanja(int idBelanja) async {
    final box = await Hive.openBox<BelanjaModel>(_boxName);
    await box.delete(idBelanja);
  }

  // FILTER
  Future<List<BelanjaModel>> getBelanjaByTanggal(DateTime start, DateTime end) async {
    final all = await getAllBelanja();
    return all.where((b) =>
        b.tanggalBelanja.isAfter(start.subtract(const Duration(days: 1))) &&
        b.tanggalBelanja.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  // SORT
  Future<List<BelanjaModel>> getSortedByTanggal({bool ascending = true}) async {
    final data = await getAllBelanja();
    data.sort((a, b) => ascending
        ? a.tanggalBelanja.compareTo(b.tanggalBelanja)
        : b.tanggalBelanja.compareTo(a.tanggalBelanja));
    return data;
  }

  // BACKUP: Export semua data ke JSON
  Future<List<Map<String, dynamic>>> exportToJson() async {
    final all = await getAllBelanja();
    return all.map((b) => b.toJson()).toList();
  }

  // IMPORT: Masukkan banyak data dari JSON
  Future<void> importFromJson(List<Map<String, dynamic>> jsonList) async {
    final box = await Hive.openBox<BelanjaModel>(_boxName);
    for (var json in jsonList) {
      final belanja = BelanjaModel.fromJson(json);
      await box.put(belanja.idBelanja, belanja);
    }
  }

  Future<void> clearAll() async {
    final box = await Hive.openBox<BelanjaModel>(_boxName);
    await box.clear();
  }
}
