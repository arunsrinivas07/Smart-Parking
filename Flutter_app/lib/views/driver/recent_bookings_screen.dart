import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/booking_controller.dart';
import '../../models/booking_model.dart';
import '../../config/theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RecentBookingsScreen extends StatefulWidget {
  const RecentBookingsScreen({super.key});

  @override
  State<RecentBookingsScreen> createState() => _RecentBookingsScreenState();
}

class _RecentBookingsScreenState extends State<RecentBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late BookingController _bookingController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _bookingController = context.read<BookingController>();
    _loadBookings();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final authState = context.read<AuthController>().state;
      if (authState.profile?.id != null) {
        await _bookingController.fetchForUser(authState.profile!.id);
      }
    } catch (e) {
      print('Error loading bookings: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Recent Bookings', style: theme.textTheme.headlineMedium),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: Icon(Icons.schedule, color: theme.colorScheme.primary),
              text: 'Current',
            ),
            Tab(
              icon: Icon(Icons.history, color: theme.colorScheme.secondary),
              text: 'Past',
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadBookings,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadBookings,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildCurrentBookingsTab(),
            _buildPastBookingsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentBookingsTab() {
    return BlocBuilder<BookingController, BookingState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        print('🔍 RecentBookings: Total bookings: ${state.bookings.length}');
        print('🔍 RecentBookings: All booking statuses: ${state.bookings.map((b) => b.status.name).toList()}');

        final currentBookings = state.bookings
            .where((b) => b.status == BookingStatus.active || 
                          b.status == BookingStatus.confirmed || 
                          b.status == BookingStatus.pending)
            .toList();

        print('🔍 RecentBookings: Current bookings (active/confirmed/pending): ${currentBookings.length}');
        print('🔍 RecentBookings: Current booking statuses: ${currentBookings.map((b) => b.status.name).toList()}');

        if (currentBookings.isEmpty) {
          return _buildEmptyState(
            icon: Icons.schedule_outlined,
            title: 'No Current Bookings',
            subtitle: 'You don\'t have any active, confirmed, or pending bookings at the moment.',
            color: Colors.blue,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: currentBookings.length,
          itemBuilder: (context, index) {
            final booking = currentBookings[index];
            return _buildCurrentBookingCard(booking);
          },
        );
      },
    );
  }

  Widget _buildPastBookingsTab() {
    return BlocBuilder<BookingController, BookingState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        print('🔍 RecentBookings: Past tab - Total bookings: ${state.bookings.length}');

        final pastBookings = state.bookings
            .where((b) => b.status == BookingStatus.completed)
            .toList();

        print('🔍 RecentBookings: Past bookings (completed): ${pastBookings.length}');

        if (pastBookings.isEmpty) {
          return _buildEmptyState(
            icon: Icons.history_outlined,
            title: 'No Past Bookings',
            subtitle: 'You don\'t have any completed or cancelled bookings yet.',
            color: Colors.grey,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pastBookings.length,
          itemBuilder: (context, index) {
            final booking = pastBookings[index];
            return _buildPastBookingCard(booking);
          },
        );
      },
    );
  }

  Widget _buildCurrentBookingCard(BookingModel booking) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status and price
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(booking.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getStatusColor(booking.status),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    booking.status.name.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(booking.status),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '₹${booking.price.toStringAsFixed(0)}',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Booking details
            _buildDetailRow('Date', _formatDate(booking.startTime)),
            _buildDetailRow('Time', _formatTime(booking.startTime, booking.endTime)),
            _buildDetailRow('Duration', booking.duration),
            _buildDetailRow('Slot ID', booking.slotId.substring(0, 8) + '...'),
            
            const SizedBox(height: 20),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _navigateToLocation(booking),
                    icon: const Icon(Icons.navigation),
                    label: const Text('Navigate'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _openARView(booking),
                    icon: const Icon(Icons.view_in_ar),
                    label: const Text('AR View'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPastBookingCard(BookingModel booking) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status and price
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(booking.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getStatusColor(booking.status),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    booking.status.name.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(booking.status),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '₹${booking.price.toStringAsFixed(0)}',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Booking details
            _buildDetailRow('Date', _formatDate(booking.startTime)),
            _buildDetailRow('Time', _formatTime(booking.startTime, booking.endTime)),
            _buildDetailRow('Duration', booking.duration),
            _buildDetailRow('Slot ID', booking.slotId.substring(0, 8) + '...'),
            
            const SizedBox(height: 20),
            
            // Book Again button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _bookAgain(booking),
                icon: const Icon(Icons.replay),
                label: const Text('Book Again'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: color.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.active:
        return Colors.green;
      case BookingStatus.confirmed:
        return Colors.blue;
      case BookingStatus.completed:
        return Colors.grey;
      case BookingStatus.pending:
      default:
        return Colors.orange;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime start, DateTime end) {
    return '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')} - ${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
  }

  void _navigateToLocation(BookingModel booking) {
    // TODO: Get parking location coordinates from the booking
    // For now, we'll use a default location or show a message
    try {
      // Extract parking space ID from the booking
      final parkingSpaceId = booking.slotId;
      
      // Navigate to the parking location using Google Maps
      _openGoogleMapsNavigation(parkingSpaceId);
      
    } catch (e) {
      print('❌ Error navigating to location: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error navigating to location: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _openGoogleMapsNavigation(String timeSlotId) async {
    try {
      print('🔍 Navigating to parking space for time slot: $timeSlotId');
      
      // First, get the parking space ID from the time slot
      final parkingSpaceId = await _getParkingSpaceIdFromTimeSlot(timeSlotId);
      
      if (parkingSpaceId == null) {
        throw 'Could not find parking space for this time slot';
      }
      
      print('🔍 Found parking space ID: $parkingSpaceId');
      
      // Now fetch parking space details to get coordinates
      final parkingSpace = await _fetchParkingSpaceDetails(parkingSpaceId);
      
      if (parkingSpace != null) {
        final latitude = parkingSpace['latitude'];
        final longitude = parkingSpace['longitude'];
        final placeName = parkingSpace['place_name'] ?? 'Parking Location';
        final address = parkingSpace['address'];
        
        print('🔍 Parking space coordinates: $latitude, $longitude');
        print('🔍 Parking space name: $placeName');
        print('🔍 Parking space address: $address');
        
        // If we have coordinates, use them for navigation
        if (latitude != null && longitude != null) {
          // Open Google Maps with navigation using coordinates
          final url = 'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&travelmode=driving';
          
          if (await canLaunchUrl(Uri.parse(url))) {
            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Navigating to $placeName...'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            throw 'Could not launch Google Maps';
          }
        } else if (address != null) {
          // If no coordinates but we have address, use address for search
          final encodedAddress = Uri.encodeComponent(address);
          final url = 'https://www.google.com/maps/search/?api=1&query=$encodedAddress';
          
          if (await canLaunchUrl(Uri.parse(url))) {
            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Searching for $placeName at $address...'),
                backgroundColor: Colors.blue,
              ),
            );
          } else {
            throw 'Could not launch Google Maps';
          }
        } else {
          // If we only have the place name, search for it
          final encodedPlaceName = Uri.encodeComponent(placeName);
          final url = 'https://www.google.com/maps/search/?api=1&query=$encodedPlaceName';
          
          if (await canLaunchUrl(Uri.parse(url))) {
            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Searching for $placeName...'),
                backgroundColor: Colors.blue,
              ),
            );
          } else {
            throw 'Could not launch Google Maps';
          }
        }
      } else {
        // If we can't get parking space details, show a helpful message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Parking location details not available. Please check your booking confirmation for address details.'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 4),
          ),
        );
        
        // Try to open Google Maps with a general search for "parking"
        try {
          final url = 'https://www.google.com/maps/search/?api=1&query=parking+near+me';
          
          if (await canLaunchUrl(Uri.parse(url))) {
            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Opening Google Maps to search for nearby parking...'),
                backgroundColor: Colors.blue,
              ),
            );
          }
        } catch (e) {
          print('❌ Could not open Google Maps fallback: $e');
        }
      }
      
    } catch (e) {
      print('❌ Error opening Google Maps: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to open navigation: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<String?> _getParkingSpaceIdFromTimeSlot(String timeSlotId) async {
    try {
      final client = Supabase.instance.client;
      
      print('🔍 Getting parking space ID for time slot: $timeSlotId');
      
      // First try to get parking_space_id
      try {
        final response = await client
            .from('parking_time_slots')
            .select('parking_space_id')
            .eq('id', timeSlotId)
            .single();
        
        final parkingSpaceId = response['parking_space_id'];
        print('🔍 Found parking space ID: $parkingSpaceId');
        
        return parkingSpaceId;
      } catch (e) {
        print('⚠️ Could not get parking_space_id, trying alternative approach: $e');
        
        // Fallback: try to get the slot_id which might be the parking space ID
        try {
          final response = await client
              .from('parking_time_slots')
              .select('slot_id')
              .eq('id', timeSlotId)
              .single();
          
          final slotId = response['slot_id'];
          print('🔍 Found slot_id (might be parking space ID): $slotId');
          
          return slotId;
        } catch (fallbackError) {
          print('❌ Fallback also failed: $fallbackError');
          return null;
        }
      }
    } catch (e) {
      print('❌ Error getting parking space ID from time slot: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> _fetchParkingSpaceDetails(String parkingSpaceId) async {
    try {
      // Import the Supabase client
      final client = Supabase.instance.client;
      
      print('🔍 Fetching parking space details for ID: $parkingSpaceId');
      
      final response = await client
          .from('parking_spaces')
          .select('latitude, longitude, place_name, address')
          .eq('id', parkingSpaceId)
          .single();
      
      print('🔍 Parking space details: $response');
      return response;
    } catch (e) {
      print('❌ Error fetching parking space details: $e');
      
      // If we can't get coordinates, try to get at least the address
      try {
        final client = Supabase.instance.client;
        final response = await client
            .from('parking_spaces')
            .select('place_name, address')
            .eq('id', parkingSpaceId)
            .single();
        
        print('🔍 Got parking space info without coordinates: $response');
        return response;
      } catch (fallbackError) {
        print('❌ Fallback error: $fallbackError');
        return null;
      }
    }
  }

  void _openARView(BookingModel booking) {
    // TODO: Implement AR view for parking slot
    Navigator.of(context).pushNamed('/ar_view', arguments: booking);
  }

  void _bookAgain(BookingModel booking) {
    // TODO: Implement book again functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Redirecting to booking screen...'),
        backgroundColor: Colors.green,
      ),
    );
    // Navigate back to booking screen
    Navigator.of(context).pop();
  }
}
