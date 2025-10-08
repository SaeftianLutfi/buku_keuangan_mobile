import 'package:hive/hive.dart';

part 'belanja_model.g.dart';

@HiveType(typeId: 2)
class BelanjaModel extends HiveObject {
  @HiveField(0)
  final int idBelanja;

  @HiveField(1)
  final int idPenjualan;

  @HiveField(2)
  final String keterangan;

  @HiveField(3)
  final int totalBiaya;

  @HiveField(4)
  final int dana;

  @HiveField(5)
  final int keuntungan;

  @HiveField(6)
  final DateTime tanggalBelanja;

  BelanjaModel({
    required this.idBelanja,
    required this.idPenjualan,
    required this.keterangan,
    required this.totalBiaya,
    required this.dana,
    required this.keuntungan,
    required this.tanggalBelanja,
  });

  // Export/backup data ke JSON
  Map<String, dynamic> toJson() {
    return {
      'idBelanja': idBelanja,
      'idPenjualan': idPenjualan,
      'keterangan': keterangan,
      'totalBiaya': totalBiaya,
      'dana': dana,
      'keuntungan': keuntungan,
      // ubah ke String agar fromJson bisa parse
      'tanggalBelanja': tanggalBelanja.toIso8601String(),
    };
  }

  // Import/restore data ke JSON
  factory BelanjaModel.fromJson(Map<String, dynamic> json) {
    return BelanjaModel(
      idBelanja: json['idBelanja'],
      idPenjualan: json['idPenjualan'],
      keterangan: json['keterangan'],
      totalBiaya: json['totalBiaya'],
      dana: json['dana'],
      keuntungan: json['keuntungan'],
      tanggalBelanja: DateTime.parse(json['tanggalBelanja']),
    );
  }
}
