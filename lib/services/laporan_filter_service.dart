import 'package:hive/hive.dart';
import '../models/laporan_model.dart';

class LaporanFilterService {
  final Box<LaporanModel> _laporanBox = Hive.box<LaporanModel>('laporanBox');

  // Ambil semua laporan
  List<LaporanModel> getAll() {
    return _laporanBox.values.toList();
  }

  // Filter berdasarkan tanggal (hari)
  List<LaporanModel> filterByHari(DateTime tanggal) {
    return _laporanBox.values.where((laporan) =>
      laporan.tanggal.year == tanggal.year &&
      laporan.tanggal.month == tanggal.month &&
      laporan.tanggal.day == tanggal.day
    ).toList();
  }

  // Filter berdasarkan minggu (minggu ke-n dalam bulan tertentu)
  List<LaporanModel> filterByMinggu(int tahun, int bulan, int minggu) {
    return _laporanBox.values.where((laporan) {
      if (laporan.tanggal.year != tahun || laporan.tanggal.month != bulan) {
        return false;
      }
      int mingguKe = ((laporan.tanggal.day - 1) ~/ 7) + 1;
      return mingguKe == minggu;
    }).toList();
  }

  // Filter berdasarkan bulan
  List<LaporanModel> filterByBulan(int tahun, int bulan) {
    return _laporanBox.values.where((laporan) =>
      laporan.tanggal.year == tahun &&
      laporan.tanggal.month == bulan
    ).toList();
  }

  // Filter berdasarkan tahun
  List<LaporanModel> filterByTahun(int tahun) {
    return _laporanBox.values.where((laporan) =>
      laporan.tanggal.year == tahun
    ).toList();
  }

  // Filter berdasarkan rentang waktu (real-time)
  List<LaporanModel> filterByRentangWaktu(DateTime mulai, DateTime selesai) {
    return _laporanBox.values.where((laporan) =>
      laporan.tanggal.isAfter(mulai.subtract(const Duration(seconds: 1))) &&
      laporan.tanggal.isBefore(selesai.add(const Duration(seconds: 1)))
    ).toList();
  }

  // Sort berdasarkan tanggal transaksi
  List<LaporanModel> sortByTanggal({bool descending = false}) {
    List<LaporanModel> sorted = _laporanBox.values.toList();
    sorted.sort((a, b) => descending
        ? b.tanggal.compareTo(a.tanggal)
        : a.tanggal.compareTo(b.tanggal));
    return sorted;
  }

  // Ambil laporan berdasarkan mode string sederhana
  List<LaporanModel> getLaporanByMode(String mode) {
    final now = DateTime.now();

    switch (mode.toLowerCase()) {
      case 'hari':
        return filterByHari(now);
      case 'minggu':
        final minggu = ((now.day - 1) ~/ 7) + 1;
        return filterByMinggu(now.year, now.month, minggu);
      case 'bulan':
        return filterByBulan(now.year, now.month);
      case 'tahun':
        return filterByTahun(now.year);
      case 'semua':
        return getAll();
      default:
        return getAll();
    }
  }
}
