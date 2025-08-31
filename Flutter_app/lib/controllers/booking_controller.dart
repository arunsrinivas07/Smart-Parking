import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_client.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';

class BookingState extends Equatable {
  final bool isLoading;
  final List<BookingModel> bookings;
  final String? errorMessage;

  const BookingState({
    this.isLoading = false,
    this.bookings = const [],
    this.errorMessage,
  });

  BookingState copyWith({
    bool? isLoading,
    List<BookingModel>? bookings,
    String? errorMessage,
  }) {
    return BookingState(
      isLoading: isLoading ?? this.isLoading,
      bookings: bookings ?? this.bookings,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, bookings, errorMessage];
}

class BookingController extends Cubit<BookingState> {
  BookingController() : super(const BookingState());
  SupabaseClient get _client => AppSupabase.client;

  Future<void> fetchForUser(String userId) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      print('🔍 BookingController: Fetching bookings for user: $userId');
      
      // Use the improved BookingService method
      final bookings = await BookingService.getBookingsForUser(userId);
      
      print('🔍 BookingController: Got ${bookings.length} bookings from service');
      emit(state.copyWith(isLoading: false, bookings: bookings));
    } catch (e) {
      print('❌ BookingController: Error fetching bookings: $e');
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> createBooking(BookingModel booking) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      // Use BookingService to create the booking
      final createdBooking = await BookingService.createBooking(booking);
      
      if (createdBooking != null) {
        // Refresh the user's bookings to include the new one
        await fetchForUser(booking.driverId);
      } else {
        emit(state.copyWith(
          isLoading: false, 
          errorMessage: 'Failed to create booking'
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false, 
        errorMessage: e.toString()
      ));
    }
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus newStatus) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      print('🔍 BookingController: Updating booking $bookingId to status ${newStatus.name}');
      
      // Use BookingService to update the booking status
      final updatedBooking = await BookingService.updateBookingStatus(bookingId, newStatus);
      
      if (updatedBooking != null) {
        // Refresh all bookings to reflect the change
        // Note: We need to refresh for all users since we don't know which user to refresh for
        // In a real app, you might want to track which user made the change
        print('✅ BookingController: Successfully updated booking status');
        
        // For now, we'll just emit the current state without loading
        emit(state.copyWith(isLoading: false));
      } else {
        emit(state.copyWith(
          isLoading: false, 
          errorMessage: 'Failed to update booking status'
        ));
      }
    } catch (e) {
      print('❌ BookingController: Error updating booking status: $e');
      emit(state.copyWith(
        isLoading: false, 
        errorMessage: e.toString()
      ));
    }
  }
}


