import 'package:hive/hive.dart';

part 'produk_model.g.dart'; // Dibuat otomatis oleh build_runner

@HiveType(typeId: 0)
class ProdukModel extends HiveObject {
  @HiveField(0)
  final int idProduk;

  @HiveField(1)
  final String namaProduk;

  @HiveField(2)
  final int harga;
  
  @HiveField(3)
  final int fee;

  @HiveField(4)
  final DateTime tanggalInput;

  ProdukModel({
    required this.idProduk, 
    required this.namaProduk, 
    required this.harga,
    required this.fee,
    required this.tanggalInput,
    });

    //eksport/backup data dari JSON
    Map<String, dynamic> toJson(){
      return {
        'idProduk': idProduk,
        'namaProduk': namaProduk,
        'harga': harga,
        'fee': fee,
        'tanggalInput': tanggalInput.toIso8601String(),
      };
    }

    //import/restore data dari JSON
    factory ProdukModel.fromJson(Map<String, dynamic> json) {
      return ProdukModel(
        idProduk: json['idProduk'],
        namaProduk: json['namaProduk'],
        harga: (json['harga'] as num).toInt(),
        fee: (json['fee'] as num).toInt(),
        tanggalInput: DateTime.parse(json['tanggalInput']),
      );
    }
}