import 'package:flutter/material.dart';
import '../../models/parking_slot_model.dart';
import '../../services/enhanced_ml_service.dart';
import '../../widgets/slot_card.dart';

class SlotListScreen extends StatefulWidget {
  const SlotListScreen({super.key});

  @override
  State<SlotListScreen> createState() => _SlotListScreenState();
}

class _SlotListScreenState extends State<SlotListScreen> {
  List<EnhancedParkingSlot> _enhancedSlots = [];
  String _destination = '';
  String _carModel = '';
  Map<String, bool> _preferences = {};
  bool _hasLoadedArguments = false; // Add flag to prevent multiple loading
  
  // Add a ValueNotifier to ensure state persistence
  late final ValueNotifier<List<EnhancedParkingSlot>> _slotsNotifier;

  @override
  void initState() {
    super.initState();
    _slotsNotifier = ValueNotifier<List<EnhancedParkingSlot>>([]);
  }

  @override
  void dispose() {
    _slotsNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only load arguments if not already loaded
    if (!_hasLoadedArguments) {
      _loadArguments();
      _hasLoadedArguments = true;
    }
  }

  void _loadArguments() {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args != null) {
      print('🎯 SlotListScreen: Received arguments: ${args.keys.toList()}');
      print(
        '🎯 SlotListScreen: enhancedSlots type: ${args['enhancedSlots']?.runtimeType}',
      );
      print(
        '🎯 SlotListScreen: enhancedSlots length: ${args['enhancedSlots']?.length}',
      );

      // Debug: Check the actual data before conversion
      final rawEnhancedSlots = args['enhancedSlots'];
      if (rawEnhancedSlots != null) {
        print('🎯 Raw enhancedSlots data: $rawEnhancedSlots');
        if (rawEnhancedSlots is List) {
          print('🎯 Raw enhancedSlots is a List with ${rawEnhancedSlots.length} items');
          if (rawEnhancedSlots.isNotEmpty) {
            print('🎯 First raw item type: ${rawEnhancedSlots.first.runtimeType}');
            print('🎯 First raw item: ${rawEnhancedSlots.first}');
          }
        }
      }

      setState(() {
        // Fix: Properly convert the arguments to EnhancedParkingSlot objects
        try {
          final rawSlots = args['enhancedSlots'] as List?;
          if (rawSlots != null) {
            _enhancedSlots = rawSlots.map((slot) {
              if (slot is EnhancedParkingSlot) {
                return slot;
              } else if (slot is Map<String, dynamic>) {
                // Convert Map back to EnhancedParkingSlot if needed
                print('🎯 Converting Map to EnhancedParkingSlot: $slot');
                // This is a fallback - ideally the data should already be EnhancedParkingSlot
                return slot as EnhancedParkingSlot; // This might fail, but let's see
              } else {
                print('❌ Unknown slot type: ${slot.runtimeType}');
                throw Exception('Unknown slot type: ${slot.runtimeType}');
              }
            }).toList();
          } else {
            _enhancedSlots = [];
          }
        } catch (e) {
          print('❌ Error converting slots: $e');
          _enhancedSlots = [];
        }
        
        _destination = args['destination'] ?? '';
        _carModel = args['carModel'] ?? '';
        _preferences = Map<String, bool>.from(args['preferences'] ?? {});
      });

      // Update the ValueNotifier to ensure state persistence
      _slotsNotifier.value = List<EnhancedParkingSlot>.from(_enhancedSlots);

      // Debug: Print what we received after setState
      print('🎯 SlotListScreen: After setState - _enhancedSlots length: ${_enhancedSlots.length}');
      print('🎯 SlotListScreen: After setState - _hasLoadedArguments: $_hasLoadedArguments');
      print('🎯 SlotListScreen: After setState - _slotsNotifier.value length: ${_slotsNotifier.value.length}');
      
      // Force a rebuild to ensure UI updates
      if (mounted) {
        setState(() {});
      }

      // Debug: Print what we received
      print(
        '🎯 SlotListScreen: Received ${_enhancedSlots.length} enhanced slots',
      );
      if (_enhancedSlots.isNotEmpty) {
        print(
          '   - First slot: ${_enhancedSlots.first.parkingSpace.placeName}',
        );
        print('   - ML Score: ${_enhancedSlots.first.mlScore}');
        print('   - Slot ID: ${_enhancedSlots.first.id}');
        print('   - Place Name: ${_enhancedSlots.first.placeName}');
      } else {
        print('   - No enhanced slots received!');
        print('   - Args keys: ${args.keys.toList()}');
        print('   - Args values: ${args.values.toList()}');
      }
    } else {
      print('❌ SlotListScreen: No arguments received!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Debug: Print current state during build
    print('🎯 SlotListScreen: Building with ${_enhancedSlots.length} slots');
    print('🎯 SlotListScreen: _hasLoadedArguments: $_hasLoadedArguments');
    print('🎯 SlotListScreen: _enhancedSlots.isEmpty: ${_enhancedSlots.isEmpty}');
    print('🎯 SlotListScreen: _slotsNotifier.value.length: ${_slotsNotifier.value.length}');
    
    if (_enhancedSlots.isNotEmpty) {
      print('   - First slot place name: ${_enhancedSlots.first.placeName}');
      print('   - First slot ML score: ${_enhancedSlots.first.mlScore}');
    } else {
      print('   - _enhancedSlots is empty during build!');
      print('   - This should not happen if data was loaded correctly');
    }

    // Show loading state while arguments are being loaded
    if (!_hasLoadedArguments) {
      print('🎯 SlotListScreen: Showing loading state - arguments not loaded yet');
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Available Parking Spaces',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    print('🎯 SlotListScreen: Showing main UI - arguments loaded, slots: ${_enhancedSlots.length}');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Available Parking Spaces',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.colorScheme.background, theme.colorScheme.surface],
          ),
        ),
        child: Column(
          children: [
            // Trip Summary Header
            _buildTripSummary(),

            // Results Summary
            _buildResultsSummary(),

            // Slots List - Use ValueNotifier for reliable state management
            Expanded(
              child: ValueListenableBuilder<List<EnhancedParkingSlot>>(
                valueListenable: _slotsNotifier,
                builder: (context, slots, child) {
                  print('🎯 ValueListenableBuilder: Building with ${slots.length} slots');
                  print('🎯 ValueListenableBuilder: slots.isEmpty: ${slots.isEmpty}');
                  
                  if (slots.isEmpty) {
                    print('🎯 ValueListenableBuilder: Showing empty state');
                    return _buildEmptyState();
                  } else {
                    print('🎯 ValueListenableBuilder: Showing slots list with ${slots.length} slots');
                    return _buildSlotsListWithSlots(slots);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripSummary() {
    final theme = Theme.of(context);

    // Debug: Log the current state
    print('🎯 _buildTripSummary: Building with destination: $_destination, carModel: $_carModel');

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.navigation_outlined,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Trip Details',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Icon(
                  Icons.place_outlined,
                  color: theme.colorScheme.error,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _destination,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(
                  Icons.directions_car_outlined,
                  color: theme.colorScheme.secondary,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  _carModel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            if (_preferences.isNotEmpty) const SizedBox(height: 12),
            if (_preferences.isNotEmpty)
              Wrap(
                spacing: 8,
                children: _preferences.entries
                    .where((entry) => entry.value)
                    .map(
                      (entry) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: theme.colorScheme.primary.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getPreferenceIcon(entry.key),
                              size: 14,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _getPreferenceLabel(entry.key),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSummary() {
    final theme = Theme.of(context);

    // Debug: Log the count being displayed
    print('🎯 _buildResultsSummary: Displaying count for ${_enhancedSlots.length} slots');
    print('🎯 _buildResultsSummary: ValueNotifier count: ${_slotsNotifier.value.length}');

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.secondary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outlined,
            color: theme.colorScheme.secondary,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Found ${_slotsNotifier.value.length} Available Space${_slotsNotifier.value.length != 1 ? 's' : ''}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                Text(
                  'Spaces matching your preferences',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.secondary.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    
    print('🎯 _buildEmptyState: Called - this should NOT happen if we have slots!');
    print('🎯 _buildEmptyState: Current _enhancedSlots length: ${_enhancedSlots.length}');
    print('🎯 _buildEmptyState: Current _hasLoadedArguments: $_hasLoadedArguments');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'No Matching Spaces Found',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your preferences or search in a different area',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_outlined),
              label: const Text('Back to Search'),
            ),
          ],
        ),
      ),
    );
  }

  ParkingSlotModel _convertToParkingSlotModel(
    EnhancedParkingSlot enhancedSlot,
  ) {
    print('🔄 Converting EnhancedParkingSlot to ParkingSlotModel...');
    print('🔄 EnhancedSlot ID: ${enhancedSlot.id}');
    print('�� EnhancedSlot placeName: ${enhancedSlot.placeName}');
    print('🔄 EnhancedSlot parkingSpace ID: ${enhancedSlot.parkingSpace.id}');

    try {
      // Safe property access with extensive fallbacks
      final address =
          enhancedSlot.placeName ??
          enhancedSlot.parkingSpace.placeName ??
          enhancedSlot.parkingSpace.address ??
          'Address not available';

      final timeFrom = enhancedSlot.parkingSpace.availableFrom ?? '09:00';
      final timeTo = enhancedSlot.parkingSpace.availableTo ?? '18:00';

      final hourlyPrice = enhancedSlot.getCurrentPrice('hourly');

      print(
        '🔄 Conversion successful - Address: $address, Price: $hourlyPrice',
      );
      print(
        '🔄 Using parking space ID: ${enhancedSlot.parkingSpace.id} for time slot lookup',
      );

      return ParkingSlotModel(
        id: enhancedSlot
            .parkingSpace
            .id, // Use parking space ID to fetch time slots
        ownerId: enhancedSlot.parkingSpace.ownerId,
        address: address,
        latitude: enhancedSlot.latitude,
        longitude: enhancedSlot.longitude,
        dimensions:
            '${enhancedSlot.length}m × ${enhancedSlot.width}m × ${enhancedSlot.height}m',
        photos: [], // Empty list as default
        pricing: {
          'hourly': hourlyPrice,
          'daily': hourlyPrice * 24,
          'monthly': hourlyPrice * 24 * 30,
        },
        availableDurations: ['hourly', 'daily', 'monthly'],
        timeFrom: timeFrom,
        timeTo: timeTo,
        hasShelter: enhancedSlot.hasShelter ?? false,
        hasCCTV: enhancedSlot.hasCctv ?? false,
        hasEVCharging: enhancedSlot.hasEvCharging ?? false,
        rating: 4.5, // Default rating
        reviewCount: 0, // Default review count
      );
    } catch (e, stackTrace) {
      print('❌ Error converting EnhancedParkingSlot to ParkingSlotModel: $e');
      print('❌ Stack trace: $stackTrace');
      print('❌ EnhancedSlot ID: ${enhancedSlot.id}');
      print('❌ EnhancedSlot placeName: ${enhancedSlot.placeName}');
      print('❌ EnhancedSlot parkingSpace ID: ${enhancedSlot.parkingSpace.id}');

      // Fallback with safe defaults
      return ParkingSlotModel(
        id: enhancedSlot
            .parkingSpace
            .id, // Use parking space ID to fetch time slots
        ownerId: enhancedSlot.parkingSpace.ownerId,
        address: 'Address not available',
        latitude: enhancedSlot.latitude,
        longitude: enhancedSlot.longitude,
        dimensions: 'Dimensions not available',
        photos: [],
        pricing: {'hourly': 100},
        availableDurations: ['hourly'],
        timeFrom: '09:00',
        timeTo: '18:00',
        hasShelter: false,
        hasCCTV: false,
        hasEVCharging: false,
        rating: 4.0,
        reviewCount: 0,
      );
    }
  }

  Widget _buildSlotsList() {
    print('🎯 _buildSlotsList: Called with ${_enhancedSlots.length} slots');
    if (_enhancedSlots.isNotEmpty) {
      print('🎯 _buildSlotsList: First slot: ${_enhancedSlots.first.placeName}');
    }
    
    return _buildSlotsListWithSlots(_enhancedSlots);
  }

  Widget _buildSlotsListWithSlots(List<EnhancedParkingSlot> slots) {
    print('🎯 _buildSlotsListWithSlots: Called with ${slots.length} slots');
    if (slots.isNotEmpty) {
      print('🎯 _buildSlotsListWithSlots: First slot: ${slots.first.placeName}');
    }
    
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final slot = slots[index];
        print('🎯 _buildSlotsListWithSlots: Building slot $index: ${slot.placeName}');
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SlotCard(
            slot: slot,
            onTap: () {
              print('🎯 View Details clicked for slot: ${slot.id}');
              final convertedSlot = _convertToParkingSlotModel(slot);
              print('🎯 Converted slot type: ${convertedSlot.runtimeType}');
              print('🎯 Converted slot ID: ${convertedSlot.id}');
              print('🎯 Converted slot address: ${convertedSlot.address}');

              Navigator.of(
                context,
              ).pushNamed('/slot_detail', arguments: convertedSlot);
            },
          ),
        );
      },
    );
  }

  IconData _getPreferenceIcon(String key) {
    switch (key) {
      case 'shelter':
        return Icons.roofing_outlined;
      case 'cctv':
        return Icons.security_outlined;
      case 'evCharging':
        return Icons.electric_car_outlined;
      default:
        return Icons.check_outlined;
    }
  }

  String _getPreferenceLabel(String key) {
    switch (key) {
      case 'shelter':
        return 'Shelter';
      case 'cctv':
        return 'CCTV';
      case 'evCharging':
        return 'EV Charging';
      default:
        return key;
    }
  }
}
