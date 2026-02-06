// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parking_lot.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ParkingLotAdapter extends TypeAdapter<ParkingLot> {
  @override
  final int typeId = 0;

  @override
  ParkingLot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ParkingLot(
      id: fields[0] as String,
      name: fields[1] as String,
      address: fields[2] as String,
      latitude: fields[3] as double,
      longitude: fields[4] as double,
      pricePerHour: fields[5] as double,
      totalSpots: fields[6] as int,
      availableSpots: fields[7] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ParkingLot obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.latitude)
      ..writeByte(4)
      ..write(obj.longitude)
      ..writeByte(5)
      ..write(obj.pricePerHour)
      ..writeByte(6)
      ..write(obj.totalSpots)
      ..writeByte(7)
      ..write(obj.availableSpots);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParkingLotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
