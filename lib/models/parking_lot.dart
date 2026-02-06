import 'package:hive/hive.dart';

part 'parking_lot.g.dart';

@HiveType(typeId: 0)
class ParkingLot {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String address;

  @HiveField(3)
  final double latitude;

  @HiveField(4)
  final double longitude;

  @HiveField(5)
  final double pricePerHour;

  @HiveField(6)
  final int totalSpots;

  @HiveField(7)
  final int availableSpots;

  ParkingLot({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.pricePerHour,
    required this.totalSpots,
    required this.availableSpots,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'pricePerHour': pricePerHour,
    'totalSpots': totalSpots,
    'availableSpots': availableSpots,
  };

  factory ParkingLot.fromJson(Map<String, dynamic> json) => ParkingLot(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    pricePerHour: (json['pricePerHour'] as num).toDouble(),
    totalSpots: json['totalSpots'] as int,
    availableSpots: json['availableSpots'] as int,
  );
}
