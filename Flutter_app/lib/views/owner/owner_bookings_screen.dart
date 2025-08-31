import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/booking_controller.dart';
import '../../models/booking_model.dart';
import '../../config/theme.dart';

class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({super.key});

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late BookingController _bookingController;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
        title: Text('Bookings Management', style: theme.textTheme.headlineMedium),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: Icon(Icons.schedule, color: theme.colorScheme.primary),
              text: 'All',
            ),
            Tab(
              icon: Icon(Icons.pending, color: Colors.orange),
              text: 'Pending',
            ),
            Tab(
              icon: Icon(Icons.check_circle, color: Colors.blue),
              text: 'Active',
            ),
            Tab(
              icon: Icon(Icons.done, color: Colors.green),
              text: 'Completed',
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
            _buildAllBookingsTab(),
            _buildPendingBookingsTab(),
            _buildActiveBookingsTab(),
            _buildCompletedBookingsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildAllBookingsTab() {
    return BlocBuilder<BookingController, BookingState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final ownerBookings = _getOwnerBookings(state.bookings);

        if (ownerBookings.isEmpty) {
          return _buildEmptyState(
            icon: Icons.bookmark_outline,
            title: 'No Bookings Found',
            subtitle: 'You don\'t have any bookings yet.',
            color: Colors.grey,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: ownerBookings.length,
          itemBuilder: (context, index) {
            final booking = ownerBookings[index];
            return _buildBookingCard(booking, showActions: true);
          },
        );
      },
    );
  }

  Widget _buildPendingBookingsTab() {
    return BlocBuilder<BookingController, BookingState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final pendingBookings = _getOwnerBookings(state.bookings)
            .where((b) => b.status == BookingStatus.pending)
            .toList();

        if (pendingBookings.isEmpty) {
          return _buildEmptyState(
            icon: Icons.pending_outlined,
            title: 'No Pending Bookings',
            subtitle: 'You don\'t have any pending bookings.',
            color: Colors.orange,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pendingBookings.length,
          itemBuilder: (context, index) {
            final booking = pendingBookings[index];
            return _buildBookingCard(booking, showActions: true);
          },
        );
      },
    );
  }

  Widget _buildActiveBookingsTab() {
    return BlocBuilder<BookingController, BookingState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final activeBookings = _getOwnerBookings(state.bookings)
            .where((b) => b.status == BookingStatus.active)
            .toList();

        if (activeBookings.isEmpty) {
          return _buildEmptyState(
            icon: Icons.check_circle_outlined,
            title: 'No Active Bookings',
            subtitle: 'You don\'t have any active bookings.',
            color: Colors.blue,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: activeBookings.length,
          itemBuilder: (context, index) {
            final booking = activeBookings[index];
            return _buildBookingCard(booking, showActions: true);
          },
        );
      },
    );
  }

  Widget _buildCompletedBookingsTab() {
    return BlocBuilder<BookingController, BookingState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final completedBookings = _getOwnerBookings(state.bookings)
            .where((b) => b.status == BookingStatus.completed)
            .toList();

        if (completedBookings.isEmpty) {
          return _buildEmptyState(
            icon: Icons.done_outlined,
            title: 'No Completed Bookings',
            subtitle: 'You don\'t have any completed bookings.',
            color: Colors.green,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: completedBookings.length,
          itemBuilder: (context, index) {
            final booking = completedBookings[index];
            return _buildBookingCard(booking, showActions: false);
          },
        );
      },
    );
  }

  List<BookingModel> _getOwnerBookings(List<BookingModel> allBookings) {
    final authState = context.read<AuthController>().state;
    if (authState.profile?.id == null) return [];
    
    return allBookings
        .where((b) => b.ownerId == authState.profile!.id)
        .toList();
  }

  Widget _buildBookingCard(BookingModel booking, {required bool showActions}) {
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
            _buildDetailRow('Driver ID', booking.driverId.substring(0, 8) + '...'),
            _buildDetailRow('Date', _formatDate(booking.startTime)),
            _buildDetailRow('Time', _formatTime(booking.startTime, booking.endTime)),
            _buildDetailRow('Duration', booking.duration),
            _buildDetailRow('Slot ID', booking.slotId.substring(0, 8) + '...'),
            
            if (showActions) ...[
              const SizedBox(height: 20),
              
              // Action buttons
              Row(
                children: [
                  if (booking.status == BookingStatus.pending) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _updateBookingStatus(booking.id, BookingStatus.confirmed),
                        icon: const Icon(Icons.check),
                        label: const Text('Confirm'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _updateBookingStatus(booking.id, BookingStatus.completed),
                        icon: const Icon(Icons.done),
                        label: const Text('Complete'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ] else if (booking.status == BookingStatus.confirmed) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _updateBookingStatus(booking.id, BookingStatus.active),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Activate'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _updateBookingStatus(booking.id, BookingStatus.completed),
                        icon: const Icon(Icons.done),
                        label: const Text('Complete'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ] else if (booking.status == BookingStatus.active) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _updateBookingStatus(booking.id, BookingStatus.completed),
                        icon: const Icon(Icons.done),
                        label: const Text('Complete'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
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

  Future<void> _updateBookingStatus(String bookingId, BookingStatus newStatus) async {
    try {
      // Update the booking status
      await _bookingController.updateBookingStatus(bookingId, newStatus);
      
      // Refresh the bookings
      await _loadBookings();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking status updated to ${newStatus.name}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('❌ Error updating booking status: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update booking status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
