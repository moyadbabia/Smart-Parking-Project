import 'package:flutter/material.dart';
import 'package:smart_parking/core/theme/app_theme.dart';
import 'package:smart_parking/models/parking_lot.dart';
import 'package:smart_parking/models/parking_spot.dart';
import 'package:smart_parking/services/data_service.dart';
import 'package:smart_parking/screens/booking_screen.dart';
import 'package:smart_parking/l10n/app_localizations.dart';

class ParkingMapScreen extends StatefulWidget {
  final ParkingLot parkingLot;

  const ParkingMapScreen({super.key, required this.parkingLot});

  @override
  State<ParkingMapScreen> createState() => _ParkingMapScreenState();
}

class _ParkingMapScreenState extends State<ParkingMapScreen> {
  final DataService _dataService = DataService();
  List<ParkingSpot> _spots = [];
  ParkingSpot? _selectedSpot;
  String _filterType = 'ALL';

  @override
  void initState() {
    super.initState();
    _loadSpots();
  }

  void _loadSpots() {
    setState(() {
      _spots = _dataService.getSpotsForLot(widget.parkingLot.id);
    });
  }

  List<ParkingSpot> get _filteredSpots {
    if (_filterType == 'ALL') return _spots;
    if (_filterType == 'VACANT') {
      return _spots.where((s) => s.status == 0).toList();
    }
    return _spots.where((s) => s.type == _filterType).toList();
  }

  Color _getSpotColor(ParkingSpot spot) {
    switch (spot.spotStatus) {
      case SpotStatus.vacant:
        return AppTheme.spotVacant;
      case SpotStatus.occupied:
        return AppTheme.spotOccupied;
      case SpotStatus.reserved:
        return AppTheme.spotReserved;
      case SpotStatus.disabled:
        return AppTheme.spotDisabled;
    }
  }

  IconData _getSpotIcon(ParkingSpot spot) {
    if (spot.type == 'DISABLED') return Icons.accessible;
    if (spot.type == 'EV') return Icons.electric_car;
    return Icons.directions_car;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.parkingLot.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _showParkingLotInfo();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildFilterBar(),
            _buildLegend(),
            Expanded(child: _buildParkingMap()),
          ],
        ),
      ),
      bottomNavigationBar: _selectedSpot != null && _selectedSpot!.status == 0
          ? _buildBottomActionBar()
          : null,
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text(
            'Filter: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('ALL', 'All Spots'),
                  _buildFilterChip('VACANT', 'Available'),
                  _buildFilterChip('DISABLED', 'Accessible'),
                  _buildFilterChip('NORMAL', 'Standard'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _filterType == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _filterType = value;
            _selectedSpot = null;
          });
        },
        selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
        checkmarkColor: AppTheme.primaryBlue,
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildLegendItem(AppTheme.spotVacant, 'Available'),
          _buildLegendItem(AppTheme.spotOccupied, 'Occupied'),
          _buildLegendItem(AppTheme.spotReserved, 'Reserved'),
          _buildLegendItem(AppTheme.spotDisabled, 'Disabled'),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildParkingMap() {
    final rows = <String>['A', 'B', 'C', 'D', 'E'];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Entrance indicator
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.arrow_downward, color: AppTheme.primaryBlue),
                SizedBox(width: 8),
                Text(
                  'ENTRANCE',
                  style: TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_downward, color: AppTheme.primaryBlue),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Parking grid
          ...rows.map((row) => _buildParkingRow(row)),
          const SizedBox(height: 16),
          // Exit indicator
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.arrow_upward, color: AppTheme.textSecondary),
                SizedBox(width: 8),
                Text(
                  'EXIT',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_upward, color: AppTheme.textSecondary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParkingRow(String row) {
    final rowSpots = _filteredSpots
        .where((spot) => spot.spotNumber.startsWith(row))
        .toList()
      ..sort((a, b) => a.spotNumber.compareTo(b.spotNumber));

    if (rowSpots.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Row $row',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: rowSpots.map((spot) => _buildSpotWidget(spot)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSpotWidget(ParkingSpot spot) {
    final isSelected = _selectedSpot?.id == spot.id;
    final isAvailable = spot.status == 0;

    return GestureDetector(
      onTap: isAvailable
          ? () {
              setState(() {
                _selectedSpot = spot;
              });
            }
          : null,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: _getSpotColor(spot),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primaryDark : Colors.transparent,
            width: 3,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getSpotIcon(spot),
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              spot.spotNumber,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.spotVacant.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppTheme.spotVacant,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Spot ${_selectedSpot!.spotNumber}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${widget.parkingLot.pricePerHour.toStringAsFixed(2)}/hour',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookingScreen(
                      parkingLot: widget.parkingLot,
                      spot: _selectedSpot!,
                    ),
                  ),
                ).then((_) {
                  Navigator.pop(context);
                });
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                'Book This Spot',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showParkingLotInfo() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.parkingLot.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.location_on, widget.parkingLot.address),
            _buildInfoRow(
                Icons.attach_money,
                '\$${widget.parkingLot.pricePerHour.toStringAsFixed(2)} per hour'),
            _buildInfoRow(Icons.local_parking,
                '${widget.parkingLot.totalSpots} total spots'),
            _buildInfoRow(Icons.check_circle,
                '${widget.parkingLot.availableSpots} available spots'),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
