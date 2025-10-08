import 'package:hive/hive.dart';

part 'penjualan_model.g.dart';

@HiveType(typeId: 1)
class PenjualanModel extends HiveObject {
  @HiveField(0)
  final int idPenjualan;

  @HiveField(1)
  final int idProduk;

  @HiveField(2)
  final int jumlah;

  @HiveField(3)
  final int totalHarga;

  @HiveField(4)
  final int pembayaran;

  @HiveField(5)
  final String metodePembayaran;

  @HiveField(6)
  final int kembalian;

  @HiveField(7)
  final DateTime tanggalPenjualan;

  PenjualanModel({
    required this.idPenjualan,
    required this.idProduk,
    required this.jumlah,
    required this.totalHarga,
    required this.pembayaran,
    required this.metodePembayaran,
    required this.kembalian,
    required this.tanggalPenjualan,
  });

  //Export/backup data ke JSON
  Map<String, dynamic> toJson() {
    return {
      'idPenjualan': idPenjualan,
      'idProduk': idProduk,
      'jumlah': jumlah,
      'totalHarga': totalHarga,
      'pembayaran': pembayaran,
      'metodePembayaran': metodePembayaran,
      'kembalian': kembalian,
      'tanggalPenjualan': tanggalPenjualan.toIso8601String(),
    };
  }

  //Import/restore data dari JSON
  factory PenjualanModel.fromJson(Map<String, dynamic> json) {
    return PenjualanModel(
      idPenjualan: json['idPenjualan'],
      idProduk: json['idProduk'],
      jumlah: json['jumlah'],
      totalHarga: json['totalHarga'],
      pembayaran: json['pembayaran'],
      metodePembayaran: json['metodePembayaran'],
      kembalian: json['kembalian'],
      tanggalPenjualan: DateTime.parse(json['tanggalPenjualan']), 
      );
  }
}