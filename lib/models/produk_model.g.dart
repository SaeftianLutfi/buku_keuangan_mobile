// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'produk_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProdukModelAdapter extends TypeAdapter<ProdukModel> {
  @override
  final int typeId = 0;

  @override
  ProdukModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProdukModel(
      idProduk: fields[0] as int,
      namaProduk: fields[1] as String,
      harga: fields[2] as int,
      fee: fields[3] as int,
      tanggalInput: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ProdukModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.idProduk)
      ..writeByte(1)
      ..write(obj.namaProduk)
      ..writeByte(2)
      ..write(obj.harga)
      ..writeByte(3)
      ..write(obj.fee)
      ..writeByte(4)
      ..write(obj.tanggalInput);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProdukModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
