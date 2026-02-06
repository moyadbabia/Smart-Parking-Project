import 'package:hive/hive.dart';

part 'parking_session.g.dart';

enum SessionStatus {
  active,
  completed,
  cancelled,
}

@HiveType(typeId: 2)
class ParkingSession {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String spotId;

  @HiveField(3)
  final String spotNumber;

  @HiveField(4)
  final String lotName;

  @HiveField(5)
  final DateTime startTime;

  @HiveField(6)
  final DateTime? endTime;

  @HiveField(7)
  final DateTime expectedEndTime;

  @HiveField(8)
  final int status; // 0=active, 1=completed, 2=cancelled

  @HiveField(9)
  final double pricePerHour;

  @HiveField(10)
  final double totalAmount;

  ParkingSession({
    required this.id,
    required this.userId,
    required this.spotId,
    required this.spotNumber,
    required this.lotName,
    required this.startTime,
    this.endTime,
    required this.expectedEndTime,
    required this.status,
    required this.pricePerHour,
    this.totalAmount = 0.0,
  });

  SessionStatus get sessionStatus {
    switch (status) {
      case 0:
        return SessionStatus.active;
      case 1:
        return SessionStatus.completed;
      case 2:
        return SessionStatus.cancelled;
      default:
        return SessionStatus.active;
    }
  }

  Duration get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  double calculateAmount() {
    final hours = duration.inMinutes / 60.0;
    return hours * pricePerHour;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'spotId': spotId,
    'spotNumber': spotNumber,
    'lotName': lotName,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'expectedEndTime': expectedEndTime.toIso8601String(),
    'status': status,
    'pricePerHour': pricePerHour,
    'totalAmount': totalAmount,
  };

  factory ParkingSession.fromJson(Map<String, dynamic> json) => ParkingSession(
    id: json['id'] as String,
    userId: json['userId'] as String,
    spotId: json['spotId'] as String,
    spotNumber: json['spotNumber'] as String,
    lotName: json['lotName'] as String,
    startTime: DateTime.parse(json['startTime'] as String),
    endTime: json['endTime'] != null ? DateTime.parse(json['endTime'] as String) : null,
    expectedEndTime: DateTime.parse(json['expectedEndTime'] as String),
    status: json['status'] as int,
    pricePerHour: (json['pricePerHour'] as num).toDouble(),
    totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
  );
}
