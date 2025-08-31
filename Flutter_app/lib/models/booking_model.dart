enum BookingStatus { pending, confirmed, active, completed }

class BookingModel {
  final String id;
  final String driverId;
  final String ownerId;
  final String slotId;
  final DateTime startTime;
  final DateTime endTime;
  final String duration; // e.g., "2 hours"
  final double price;
  final BookingStatus status;

  const BookingModel({
    required this.id,
    required this.driverId,
    required this.ownerId,
    required this.slotId,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.price,
    required this.status,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // Add null checks and debug logging
    print('🔍 BookingModel.fromJson - Raw JSON: $json');
    
    // Check for null values in required fields
    if (json['id'] == null) {
      throw FormatException('Booking ID cannot be null');
    }
    if (json['driver_id'] == null) {
      throw FormatException('Driver ID cannot be null');
    }
    if (json['owner_id'] == null) {
      throw FormatException('Owner ID cannot be null');
    }
    if (json['slot_id'] == null) {
      throw FormatException('Slot ID cannot be null');
    }
    if (json['start_time'] == null) {
      throw FormatException('Start time cannot be null');
    }
    if (json['end_time'] == null) {
      throw FormatException('End time cannot be null');
    }
    if (json['price'] == null) {
      throw FormatException('Price cannot be null');
    }
    if (json['status'] == null) {
      throw FormatException('Status cannot be null');
    }

    return BookingModel(
      id: json['id'].toString(),
      driverId: json['driver_id'].toString(),
      ownerId: json['owner_id'].toString(),
      slotId: json['slot_id'].toString(),
      startTime: DateTime.parse(json['start_time'].toString()),
      endTime: DateTime.parse(json['end_time'].toString()),
      duration: json['duration']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: _statusFromString(json['status']?.toString()),
    );
  }

  static BookingStatus _statusFromString(String? value) {
    switch (value) {
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'active':
        return BookingStatus.active;
      case 'completed':
        return BookingStatus.completed;
      case 'pending':
      default:
        return BookingStatus.pending;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_id': driverId,
      'owner_id': ownerId,
      'slot_id': slotId,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'duration': duration,
      'price': price,
      'status': status.name,
    };
  }
}


