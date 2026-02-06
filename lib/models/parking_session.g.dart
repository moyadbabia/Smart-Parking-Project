// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parking_session.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ParkingSessionAdapter extends TypeAdapter<ParkingSession> {
  @override
  final int typeId = 2;

  @override
  ParkingSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ParkingSession(
      id: fields[0] as String,
      userId: fields[1] as String,
      spotId: fields[2] as String,
      spotNumber: fields[3] as String,
      lotName: fields[4] as String,
      startTime: fields[5] as DateTime,
      endTime: fields[6] as DateTime?,
      expectedEndTime: fields[7] as DateTime,
      status: fields[8] as int,
      pricePerHour: fields[9] as double,
      totalAmount: fields[10] as double,
    );
  }

  @override
  void write(BinaryWriter writer, ParkingSession obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.spotId)
      ..writeByte(3)
      ..write(obj.spotNumber)
      ..writeByte(4)
      ..write(obj.lotName)
      ..writeByte(5)
      ..write(obj.startTime)
      ..writeByte(6)
      ..write(obj.endTime)
      ..writeByte(7)
      ..write(obj.expectedEndTime)
      ..writeByte(8)
      ..write(obj.status)
      ..writeByte(9)
      ..write(obj.pricePerHour)
      ..writeByte(10)
      ..write(obj.totalAmount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParkingSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
