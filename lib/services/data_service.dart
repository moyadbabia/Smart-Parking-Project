import 'package:hive/hive.dart';
import 'package:smart_parking/models/parking_lot.dart';
import 'package:smart_parking/models/parking_spot.dart';
import 'package:smart_parking/models/parking_session.dart';

class DataService {
  static const String _lotBoxName = 'parking_lots';
  static const String _spotBoxName = 'parking_spots';
  static const String _sessionBoxName = 'parking_sessions';

  // Initialize Hive boxes
  Future<void> initializeData() async {
    await Hive.openBox<ParkingLot>(_lotBoxName);
    await Hive.openBox<ParkingSpot>(_spotBoxName);
    await Hive.openBox<ParkingSession>(_sessionBoxName);

    // Add sample data if boxes are empty
    final lotBox = Hive.box<ParkingLot>(_lotBoxName);
    if (lotBox.isEmpty) {
      await _createSampleData();
    }
  }

  Future<void> _createSampleData() async {
    final lotBox = Hive.box<ParkingLot>(_lotBoxName);
    final spotBox = Hive.box<ParkingSpot>(_spotBoxName);

    // Create sample parking lots (SAR pricing for KSA market)
    final lots = [
      ParkingLot(
        id: 'lot_001',
        name: 'موقف وسط البلد',
        address: 'شارع الملك فهد، الرياض',
        latitude: 24.7136,
        longitude: 46.6753,
        pricePerHour: 15.0, // SAR per hour
        totalSpots: 50,
        availableSpots: 23,
      ),
      ParkingLot(
        id: 'lot_002',
        name: 'موقف المطار الدولي',
        address: 'طريق المطار، صالة رقم 1',
        latitude: 24.9574,
        longitude: 46.6989,
        pricePerHour: 25.0, // SAR per hour
        totalSpots: 100,
        availableSpots: 45,
      ),
      ParkingLot(
        id: 'lot_003',
        name: 'موقف المول التجاري',
        address: 'شارع العليا، مركز التسوق',
        latitude: 24.7254,
        longitude: 46.6764,
        pricePerHour: 10.0, // SAR per hour
        totalSpots: 200,
        availableSpots: 120,
      ),
    ];

    for (final lot in lots) {
      await lotBox.put(lot.id, lot);
    }

    // Create sample spots for first parking lot
    final spotStatuses = [0, 0, 1, 0, 1, 0, 0, 1, 0, 0, // Row 1 (A1-A10)
                          1, 0, 0, 0, 1, 0, 1, 0, 0, 0, // Row 2 (B1-B10)
                          0, 0, 0, 1, 0, 0, 0, 0, 1, 0, // Row 3 (C1-C10)
                          0, 1, 0, 0, 0, 1, 0, 0, 0, 0, // Row 4 (D1-D10)
                          0, 0, 0, 0, 0, 0, 1, 0, 0, 1]; // Row 5 (E1-E10)

    final rows = ['A', 'B', 'C', 'D', 'E'];
    int spotIndex = 0;

    for (int row = 0; row < rows.length; row++) {
      for (int num = 1; num <= 10; num++) {
        final spotNumber = '${rows[row]}$num';
        final spot = ParkingSpot(
          id: 'spot_${rows[row]}_$num',
          lotId: 'lot_001',
          spotNumber: spotNumber,
          status: spotStatuses[spotIndex],
          type: (num == 1 || num == 10) ? 'DISABLED' : 'NORMAL',
          confidence: 0.95,
          updatedAt: DateTime.now(),
        );
        await spotBox.put(spot.id, spot);
        spotIndex++;
      }
    }
  }

  // Get all parking lots
  List<ParkingLot> getAllParkingLots() {
    final box = Hive.box<ParkingLot>(_lotBoxName);
    return box.values.toList();
  }

  // Get parking lot by ID
  ParkingLot? getParkingLot(String id) {
    final box = Hive.box<ParkingLot>(_lotBoxName);
    return box.get(id);
  }

  // Get spots for a parking lot
  List<ParkingSpot> getSpotsForLot(String lotId) {
    final box = Hive.box<ParkingSpot>(_spotBoxName);
    return box.values.where((spot) => spot.lotId == lotId).toList();
  }

  // Get spot by ID
  ParkingSpot? getSpot(String id) {
    final box = Hive.box<ParkingSpot>(_spotBoxName);
    return box.get(id);
  }

  // Update spot status
  Future<void> updateSpotStatus(String spotId, int newStatus) async {
    final box = Hive.box<ParkingSpot>(_spotBoxName);
    final spot = box.get(spotId);
    if (spot != null) {
      final updatedSpot = ParkingSpot(
        id: spot.id,
        lotId: spot.lotId,
        spotNumber: spot.spotNumber,
        status: newStatus,
        type: spot.type,
        confidence: spot.confidence,
        updatedAt: DateTime.now(),
      );
      await box.put(spotId, updatedSpot);
    }
  }

  // Create parking session
  Future<void> createSession(ParkingSession session) async {
    final box = Hive.box<ParkingSession>(_sessionBoxName);
    await box.put(session.id, session);
    // Update spot status to reserved/occupied
    await updateSpotStatus(session.spotId, 2); // Reserved
  }

  // Get active session for user
  ParkingSession? getActiveSession(String userId) {
    final box = Hive.box<ParkingSession>(_sessionBoxName);
    try {
      return box.values.firstWhere(
        (session) => session.userId == userId && session.status == 0,
      );
    } catch (e) {
      return null;
    }
  }

  // End parking session
  Future<void> endSession(String sessionId) async {
    final box = Hive.box<ParkingSession>(_sessionBoxName);
    final session = box.get(sessionId);
    if (session != null) {
      final updatedSession = ParkingSession(
        id: session.id,
        userId: session.userId,
        spotId: session.spotId,
        spotNumber: session.spotNumber,
        lotName: session.lotName,
        startTime: session.startTime,
        endTime: DateTime.now(),
        expectedEndTime: session.expectedEndTime,
        status: 1, // Completed
        pricePerHour: session.pricePerHour,
        totalAmount: session.calculateAmount(),
      );
      await box.put(sessionId, updatedSession);
      // Update spot status back to vacant
      await updateSpotStatus(session.spotId, 0);
    }
  }

  // Get all sessions for user (history)
  List<ParkingSession> getUserSessions(String userId) {
    final box = Hive.box<ParkingSession>(_sessionBoxName);
    return box.values
        .where((session) => session.userId == userId)
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }
}
