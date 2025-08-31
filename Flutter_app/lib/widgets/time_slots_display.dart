import 'package:flutter/material.dart';
import '../models/parking_time_slot_model.dart';
import '../services/parking_time_slot_service.dart';

class TimeSlotsDisplay extends StatefulWidget {
  final List<ParkingTimeSlot> slots;
  final Function(List<ParkingTimeSlot>)? onSlotsUpdated;
  final bool isPreview; // True when showing preview in form, false when managing existing slots

  const TimeSlotsDisplay({
    super.key,
    required this.slots,
    this.onSlotsUpdated,
    this.isPreview = false,
  });

  @override
  State<TimeSlotsDisplay> createState() => _TimeSlotsDisplayState();
}

class _TimeSlotsDisplayState extends State<TimeSlotsDisplay> {
  late List<ParkingTimeSlot> _slots;

  @override
  void initState() {
    super.initState();
    _slots = List.from(widget.slots);
  }

  @override
  void didUpdateWidget(TimeSlotsDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.slots != oldWidget.slots) {
      setState(() {
        _slots = List.from(widget.slots);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_slots.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatusSummary(),
        const SizedBox(height: 12),
        _buildSlotsList(),
        if (!widget.isPreview && _slots.any((slot) => !slot.isBooked))
          _buildRegenerateButton(),
      ],
    );
  }

  Widget _buildStatusSummary() {
    final totalSlots = _slots.length;
    final activeSlots = _slots.where((slot) => slot.isActive).length;
    final availableSlots = _slots.where((slot) => slot.isAvailable).length;
    final bookedSlots = _slots.where((slot) => slot.isBooked).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.schedule,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                widget.isPreview ? 'Generated Time Slots' : 'Time Slots Management',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatusChip('Total', totalSlots, Colors.blue),
              const SizedBox(width: 8),
              _buildStatusChip('Active', activeSlots, Colors.green),
              const SizedBox(width: 8),
              _buildStatusChip('Available', availableSlots, Colors.blue),
              if (bookedSlots > 0) ...[
                const SizedBox(width: 8),
                _buildStatusChip('Booked', bookedSlots, Colors.red),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color.withValues(alpha: 0.8),
        ),
      ),
    );
  }

  Widget _buildSlotsList() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _slots.length,
        itemBuilder: (context, index) {
          return _buildSlotCard(_slots[index], index);
        },
      ),
    );
  }

  Widget _buildSlotCard(ParkingTimeSlot slot, int index) {
    final theme = Theme.of(context);
    final isAvailable = slot.isAvailable;
    final isBooked = slot.isBooked;

    Color cardColor;
    Color textColor;
    IconData statusIcon;

    if (isBooked) {
      cardColor = theme.colorScheme.error.withValues(alpha: 0.1);
      textColor = theme.colorScheme.error;
      statusIcon = Icons.event_busy_outlined;
    } else if (isAvailable) {
      cardColor = theme.colorScheme.primary.withValues(alpha: 0.1);
      textColor = theme.colorScheme.primary;
      statusIcon = Icons.check_circle_outline;
    } else {
      cardColor = theme.colorScheme.onSurface.withValues(alpha: 0.05);
      textColor = theme.colorScheme.onSurface.withValues(alpha: 0.7);
      statusIcon = Icons.schedule;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(statusIcon, color: textColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Slot ${index + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    '${slot.formattedStartTime} - ${slot.formattedEndTime}',
                    style: TextStyle(
                      fontSize: 12,
                      color: textColor.withValues(alpha: 0.8),
                    ),
                  ),
                  Text(
                    'Duration: ${slot.durationMinutes} min',
                    style: TextStyle(
                      fontSize: 11,
                      color: textColor.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            if (!widget.isPreview && !isBooked) ...[
              IconButton(
                onPressed: () => _toggleSlotAvailability(slot),
                icon: Icon(
                  isAvailable ? Icons.pause : Icons.play_arrow,
                  color: textColor,
                ),
                tooltip: isAvailable ? 'Pause Slot' : 'Activate Slot',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.schedule_outlined,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              'No time slots generated',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Set available hours and rental mode to generate slots',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegenerateButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: _showRegenerateDialog,
          icon: const Icon(Icons.refresh),
          label: const Text('Regenerate Slots'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.orange,
            side: const BorderSide(color: Colors.orange),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }

  void _toggleSlotAvailability(ParkingTimeSlot slot) async {
    try {
      await ParkingTimeSlotService.toggleSlotAvailability(slot.id, !slot.isAvailable);
      
      // Refresh the slots
      if (mounted) {
        setState(() {
          // The slots will be refreshed by the parent widget
        });
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Slot ${slot.isAvailable ? 'paused' : 'activated'} successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to toggle slot: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showRegenerateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Regenerate Time Slots'),
        content: const Text(
          'This will delete all current slots (except booked ones) and generate new slots based on current settings.\n\nAre you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // This would need to be handled by the parent widget
              // as it has access to the form data
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please update available hours first, then slots will be regenerated automatically'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Regenerate'),
          ),
        ],
      ),
    );
  }
}
