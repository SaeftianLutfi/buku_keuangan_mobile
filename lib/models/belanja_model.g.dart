// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'belanja_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BelanjaModelAdapter extends TypeAdapter<BelanjaModel> {
  @override
  final int typeId = 2;

  @override
  BelanjaModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BelanjaModel(
      idBelanja: fields[0] as int,
      idPenjualan: fields[1] as int,
      keterangan: fields[2] as String,
      totalBiaya: fields[3] as int,
      dana: fields[4] as int,
      keuntungan: fields[5] as int,
      tanggalBelanja: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, BelanjaModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.idBelanja)
      ..writeByte(1)
      ..write(obj.idPenjualan)
      ..writeByte(2)
      ..write(obj.keterangan)
      ..writeByte(3)
      ..write(obj.totalBiaya)
      ..writeByte(4)
      ..write(obj.dana)
      ..writeByte(5)
      ..write(obj.keuntungan)
      ..writeByte(6)
      ..write(obj.tanggalBelanja);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BelanjaModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
