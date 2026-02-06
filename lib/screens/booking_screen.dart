import 'package:flutter/material.dart';
import 'package:smart_parking/core/theme/app_theme.dart';
import 'package:smart_parking/core/utils/currency_utils.dart';
import 'package:smart_parking/models/parking_lot.dart';
import 'package:smart_parking/models/parking_spot.dart';
import 'package:smart_parking/models/parking_session.dart';
import 'package:smart_parking/services/data_service.dart';
import 'package:intl/intl.dart';

class BookingScreen extends StatefulWidget {
  final ParkingLot parkingLot;
  final ParkingSpot spot;

  const BookingScreen({
    super.key,
    required this.parkingLot,
    required this.spot,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final DataService _dataService = DataService();
  double _selectedHours = 2.0;
  String _selectedPaymentMethod = 'Apple Pay';

  double get _estimatedCost => _selectedHours * widget.parkingLot.pricePerHour;

  Future<void> _startParking() async {
    final session = ParkingSession(
      id: 'session_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user_001',
      spotId: widget.spot.id,
      spotNumber: widget.spot.spotNumber,
      lotName: widget.parkingLot.name,
      startTime: DateTime.now(),
      expectedEndTime: DateTime.now().add(Duration(
        minutes: (_selectedHours * 60).round(),
      )),
      status: 0, // Active
      pricePerHour: widget.parkingLot.pricePerHour,
    );

    await _dataService.createSession(session);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Parking session started successfully!'),
          backgroundColor: AppTheme.spotVacant,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Parking Spot'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSpotInfoCard(),
              const SizedBox(height: 24),
              _buildDurationSelector(),
              const SizedBox(height: 24),
              _buildPaymentMethodSelector(),
              const SizedBox(height: 24),
              _buildCostSummary(),
              const SizedBox(height: 32),
              _buildStartButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpotInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.spotVacant.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_parking,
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
                        'Spot ${widget.spot.spotNumber}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.parkingLot.name,
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.location_on,
              widget.parkingLot.address,
            ),
            _buildInfoRow(
              Icons.attach_money,
              CurrencyUtils.formatPricePerHour(widget.parkingLot.pricePerHour, 'ar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Parking Duration',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_selectedHours.toStringAsFixed(1)} hours',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Until ${DateFormat('h:mm a').format(DateTime.now().add(Duration(minutes: (_selectedHours * 60).round())))}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Slider(
              value: _selectedHours,
              min: 0.5,
              max: 8.0,
              divisions: 15,
              label: '${_selectedHours.toStringAsFixed(1)} hrs',
              onChanged: (value) {
                setState(() {
                  _selectedHours = value;
                });
              },
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildQuickDurationButton(1.0, '1hr'),
                _buildQuickDurationButton(2.0, '2hr'),
                _buildQuickDurationButton(4.0, '4hr'),
                _buildQuickDurationButton(8.0, '8hr'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickDurationButton(double hours, String label) {
    final isSelected = _selectedHours == hours;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: OutlinedButton(
          onPressed: () {
            setState(() {
              _selectedHours = hours;
            });
          },
          style: OutlinedButton.styleFrom(
            backgroundColor:
                isSelected ? AppTheme.primaryBlue : Colors.transparent,
            foregroundColor:
                isSelected ? Colors.white : AppTheme.primaryBlue,
            side: BorderSide(
              color: AppTheme.primaryBlue,
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildPaymentOption('Apple Pay', Icons.apple),
            _buildPaymentOption('Visa •••• 4242', Icons.credit_card),
            _buildPaymentOption('Mastercard •••• 8888', Icons.credit_card),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String title, IconData icon) {
    final isSelected = _selectedPaymentMethod == title;
    return ListTile(
      leading: Radio<String>(
        value: title,
        groupValue: _selectedPaymentMethod,
        onChanged: (value) {
          setState(() {
            _selectedPaymentMethod = value!;
          });
        },
        activeColor: AppTheme.primaryBlue,
      ),
      title: Row(
        children: [
          Icon(icon, color: AppTheme.textPrimary),
          const SizedBox(width: 12),
          Text(title),
        ],
      ),
      selected: isSelected,
      onTap: () {
        setState(() {
          _selectedPaymentMethod = title;
        });
      },
    );
  }

  Widget _buildCostSummary() {
    return Card(
      color: AppTheme.primaryBlue.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Duration',
                  style: TextStyle(fontSize: 16),
                ),
                Text(
                  '${_selectedHours.toStringAsFixed(1)} hours',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rate',
                  style: TextStyle(fontSize: 16),
                ),
                Text(
                  '\$${widget.parkingLot.pricePerHour.toStringAsFixed(2)}/hour',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Estimated Total',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${_estimatedCost.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartButton() {
    return ElevatedButton(
      onPressed: _startParking,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
      ),
      child: const Text(
        'Start Parking',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
