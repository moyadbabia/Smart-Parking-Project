import 'package:hive/hive.dart';

part 'parking_spot.g.dart';

enum SpotStatus {
  vacant,
  occupied,
  reserved,
  disabled,
}

@HiveType(typeId: 1)
class ParkingSpot {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String lotId;

  @HiveField(2)
  final String spotNumber;

  @HiveField(3)
  final int status; // 0=vacant, 1=occupied, 2=reserved, 3=disabled

  @HiveField(4)
  final String type; // NORMAL, DISABLED, EV

  @HiveField(5)
  final double? confidence;

  @HiveField(6)
  final DateTime updatedAt;

  ParkingSpot({
    required this.id,
    required this.lotId,
    required this.spotNumber,
    required this.status,
    this.type = 'NORMAL',
    this.confidence,
    required this.updatedAt,
  });

  SpotStatus get spotStatus {
    switch (status) {
      case 0:
        return SpotStatus.vacant;
      case 1:
        return SpotStatus.occupied;
      case 2:
        return SpotStatus.reserved;
      case 3:
        return SpotStatus.disabled;
      default:
        return SpotStatus.vacant;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'lotId': lotId,
    'spotNumber': spotNumber,
    'status': status,
    'type': type,
    'confidence': confidence,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory ParkingSpot.fromJson(Map<String, dynamic> json) => ParkingSpot(
    id: json['id'] as String,
    lotId: json['lotId'] as String,
    spotNumber: json['spotNumber'] as String,
    status: json['status'] as int,
    type: json['type'] as String? ?? 'NORMAL',
    confidence: json['confidence'] as double?,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}
