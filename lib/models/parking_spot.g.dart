// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parking_spot.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ParkingSpotAdapter extends TypeAdapter<ParkingSpot> {
  @override
  final int typeId = 1;

  @override
  ParkingSpot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ParkingSpot(
      id: fields[0] as String,
      lotId: fields[1] as String,
      spotNumber: fields[2] as String,
      status: fields[3] as int,
      type: fields[4] as String,
      confidence: fields[5] as double?,
      updatedAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ParkingSpot obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.lotId)
      ..writeByte(2)
      ..write(obj.spotNumber)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.confidence)
      ..writeByte(6)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParkingSpotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
