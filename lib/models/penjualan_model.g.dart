// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'penjualan_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PenjualanModelAdapter extends TypeAdapter<PenjualanModel> {
  @override
  final int typeId = 1;

  @override
  PenjualanModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PenjualanModel(
      idPenjualan: fields[0] as int,
      idProduk: fields[1] as int,
      jumlah: fields[2] as int,
      totalHarga: fields[3] as int,
      pembayaran: fields[4] as int,
      metodePembayaran: fields[5] as String,
      kembalian: fields[6] as int,
      tanggalPenjualan: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PenjualanModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.idPenjualan)
      ..writeByte(1)
      ..write(obj.idProduk)
      ..writeByte(2)
      ..write(obj.jumlah)
      ..writeByte(3)
      ..write(obj.totalHarga)
      ..writeByte(4)
      ..write(obj.pembayaran)
      ..writeByte(5)
      ..write(obj.metodePembayaran)
      ..writeByte(6)
      ..write(obj.kembalian)
      ..writeByte(7)
      ..write(obj.tanggalPenjualan);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PenjualanModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
