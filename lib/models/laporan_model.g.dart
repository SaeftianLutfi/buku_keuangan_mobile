// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laporan_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LaporanModelAdapter extends TypeAdapter<LaporanModel> {
  @override
  final int typeId = 3;

  @override
  LaporanModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LaporanModel(
      idLaporan: fields[0] as int,
      tanggal: fields[1] as DateTime,
      keterangan: fields[2] as String,
      totalPendapatan: fields[3] as int,
      totalBiaya: fields[4] as int,
      keuntungan: fields[5] as int,
      sumber: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, LaporanModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.idLaporan)
      ..writeByte(1)
      ..write(obj.tanggal)
      ..writeByte(2)
      ..write(obj.keterangan)
      ..writeByte(3)
      ..write(obj.totalPendapatan)
      ..writeByte(4)
      ..write(obj.totalBiaya)
      ..writeByte(5)
      ..write(obj.keuntungan)
      ..writeByte(6)
      ..write(obj.sumber);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LaporanModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
