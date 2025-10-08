import 'package:hive/hive.dart';

part 'laporan_model.g.dart';

@HiveType(typeId: 3)
class LaporanModel extends HiveObject {
  @HiveField(0)
  final int idLaporan;

  @HiveField(1)
  final DateTime tanggal; // tanggal transaksi

  @HiveField(2)
  final String keterangan; // contoh: "Penjualan Produk A" atau "Belanja Bahan B"

  @HiveField(3)
  final int totalPendapatan; // total penjualan

  @HiveField(4)
  final int totalBiaya; // total belanja

  @HiveField(5)
  final int keuntungan; // totalPendapatan - totalBiaya

  @HiveField(6)
  final String sumber; // "Penjualan" atau "Belanja"

  LaporanModel({
    required this.idLaporan,
    required this.tanggal,
    required this.keterangan,
    required this.totalPendapatan,
    required this.totalBiaya,
    required this.keuntungan,
    required this.sumber,
  });

  // Export/backup data ke JSON
  Map<String, dynamic> toJson() {
    return {
      'idLaporan': idLaporan,
      'tanggal': tanggal.toIso8601String(),
      'keterangan': keterangan,
      'totalPendapatan': totalPendapatan,
      'totalBiaya': totalBiaya,
      'keuntungan': keuntungan,
      'sumber': sumber,
    };
  }

  // Import/restore data dari JSON
  factory LaporanModel.fromJson(Map<String, dynamic> json) {
    return LaporanModel(
      idLaporan: json['idLaporan'],
      tanggal: DateTime.parse(json['tanggal']),
      keterangan: json['keterangan'],
      totalPendapatan: json['totalPendapatan'],
      totalBiaya: json['totalBiaya'],
      keuntungan: json['keuntungan'],
      sumber: json['sumber'],
    );
  }

  get tahun => null;
}
