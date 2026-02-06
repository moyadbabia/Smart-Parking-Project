import 'dart:async';
import 'package:flutter/material.dart';
import 'package:smart_parking/core/theme/app_theme.dart';
import 'package:smart_parking/models/parking_session.dart';
import 'package:smart_parking/services/data_service.dart';
import 'package:intl/intl.dart';

class ActiveSessionScreen extends StatefulWidget {
  final ParkingSession session;
  final VoidCallback onSessionEnded;

  const ActiveSessionScreen({
    super.key,
    required this.session,
    required this.onSessionEnded,
  });

  @override
  State<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen> {
  final DataService _dataService = DataService();
  late Timer _timer;
  Duration _elapsed = Duration.zero;
  bool _isEnding = false;

  @override
  void initState() {
    super.initState();
    _updateElapsed();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _updateElapsed();
        });
      }
    });
  }

  void _updateElapsed() {
    _elapsed = DateTime.now().difference(widget.session.startTime);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double _calculateCurrentCost() {
    final hours = _elapsed.inMinutes / 60.0;
    return hours * widget.session.pricePerHour;
  }

  Future<void> _endSession() async {
    setState(() {
      _isEnding = true;
    });

    try {
      await _dataService.endSession(widget.session.id);
      
      if (mounted) {
        // Show completion dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Session Completed'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Duration: ${_formatDuration(_elapsed)}'),
                const SizedBox(height: 8),
                Text(
                  'Total Cost: \$${_calculateCurrentCost().toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Payment will be processed using your selected method.'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Close session screen
                  widget.onSessionEnded();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error ending session: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isEnding = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final remainingTime = widget.session.expectedEndTime.difference(DateTime.now());
    final isOvertime = remainingTime.isNegative;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Parking Session'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTimerCard(),
              const SizedBox(height: 24),
              _buildLocationCard(),
              const SizedBox(height: 24),
              _buildCostCard(),
              const SizedBox(height: 24),
              _buildTimelineCard(isOvertime, remainingTime),
              const SizedBox(height: 32),
              _buildEndButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimerCard() {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryBlue, AppTheme.primaryDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            const Icon(
              Icons.timer,
              color: Colors.white,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'ELAPSED TIME',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatDuration(_elapsed),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Parking Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              Icons.local_parking,
              'Spot Number',
              widget.session.spotNumber,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              Icons.location_on,
              'Location',
              widget.session.lotName,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              Icons.access_time,
              'Started',
              DateFormat('MMM dd, yyyy - h:mm a').format(widget.session.startTime),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryBlue, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCostCard() {
    final currentCost = _calculateCurrentCost();
    return Card(
      color: AppTheme.primaryBlue.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Cost',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${widget.session.pricePerHour.toStringAsFixed(2)}/hr',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            Text(
              '\$${currentCost.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineCard(bool isOvertime, Duration remainingTime) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Session Timeline',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTimelineItem(
              'Started',
              DateFormat('h:mm a').format(widget.session.startTime),
              true,
            ),
            _buildTimelineLine(),
            _buildTimelineItem(
              'Expected End',
              DateFormat('h:mm a').format(widget.session.expectedEndTime),
              false,
            ),
            if (isOvertime) ...[
              _buildTimelineLine(),
              _buildTimelineItem(
                'Overtime',
                '${remainingTime.abs().inMinutes} min over',
                false,
                color: AppTheme.spotOccupied,
              ),
            ] else ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.spotVacant.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, color: AppTheme.spotVacant),
                    const SizedBox(width: 8),
                    Text(
                      '${remainingTime.inMinutes} minutes remaining',
                      style: const TextStyle(
                        color: AppTheme.spotVacant,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(String label, String value, bool isPast,
      {Color? color}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color ?? (isPast ? AppTheme.primaryBlue : Colors.grey),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineLine() {
    return Container(
      margin: const EdgeInsets.only(left: 5.5, top: 4, bottom: 4),
      width: 1,
      height: 24,
      color: Colors.grey.shade300,
    );
  }

  Widget _buildEndButton() {
    return ElevatedButton(
      onPressed: _isEnding ? null : _endSession,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
        backgroundColor: AppTheme.spotOccupied,
      ),
      child: _isEnding
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : const Text(
              'End Parking Session',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
    );
  }
}
