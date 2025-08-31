class ParkingTimeSlot {
  final String id;
  final String parkingSpaceId;
  final int slotNumber;
  final String startTime; // HH:mm format
  final String endTime; // HH:mm format
  final int startMinutes;
  final int endMinutes;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ParkingTimeSlot({
    required this.id,
    required this.parkingSpaceId,
    required this.slotNumber,
    required this.startTime,
    required this.endTime,
    required this.startMinutes,
    required this.endMinutes,
    required this.isAvailable,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ParkingTimeSlot.fromJson(Map<String, dynamic> json) {
    return ParkingTimeSlot(
      id: json['id'],
      parkingSpaceId: json['parking_space_id'],
      slotNumber: json['slot_number'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      startMinutes: json['start_minutes'],
      endMinutes: json['end_minutes'],
      isAvailable: json['is_available'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parking_space_id': parkingSpaceId,
      'slot_number': slotNumber,
      'start_time': startTime,
      'end_time': endTime,
      'start_minutes': startMinutes,
      'end_minutes': endMinutes,
      'is_available': isAvailable,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ParkingTimeSlot copyWith({
    String? id,
    String? parkingSpaceId,
    int? slotNumber,
    String? startTime,
    String? endTime,
    int? startMinutes,
    int? endMinutes,
    bool? isAvailable,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ParkingTimeSlot(
      id: id ?? this.id,
      parkingSpaceId: parkingSpaceId ?? this.parkingSpaceId,
      slotNumber: slotNumber ?? this.slotNumber,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get display time range (e.g., "8:00 AM - 9:00 AM")
  String get displayTimeRange {
    return '$formattedStartTime - $formattedEndTime';
  }

  /// Get formatted start time (e.g., "8:00 AM")
  String get formattedStartTime {
    return _formatTime(startTime);
  }

  /// Get formatted end time (e.g., "9:00 AM")
  String get formattedEndTime {
    return _formatTime(endTime);
  }

  /// Duration in minutes
  int get durationMinutes {
    return endMinutes - startMinutes;
  }

  /// Check if this slot is active (can be booked)
  bool get isActive => isAvailable;

  /// Check if this slot is currently booked
  bool get isBooked => !isAvailable;

  static DateTime _parseTime(String timeString) {
    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  static String _formatTime(String timeString) {
    final time = _parseTime(timeString);
    final hour = time.hour;
    final minute = time.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }
}
