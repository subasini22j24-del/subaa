import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';
import '../models/stay.dart';
import '../services/booking_database.dart';
import '../theme/app_theme.dart';
import '../utils/booking_filters.dart';
import '../widgets/booking_card.dart';
import 'booking_detail_screen.dart';
import 'booking_form_screen.dart';

class OrganizerScreen extends StatefulWidget {
  const OrganizerScreen({super.key});

  @override
  State<OrganizerScreen> createState() => _OrganizerScreenState();
}

class _OrganizerScreenState extends State<OrganizerScreen> {
  static const _legacyStorageKey = 'staywise.stays';

  final _searchController = TextEditingController();
  List<Booking> _bookings = [];
  BookingStatus _selectedStatus = BookingStatus.upcoming;
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      await _migrateLegacyStays();
      final bookings = await BookingDatabase.instance.fetchBookings();
      if (!mounted) return;
      setState(() {
        _bookings = bookings;
        _loading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Could not load your bookings: $error';
      });
    }
  }

  Future<void> _migrateLegacyStays() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getStringList(_legacyStorageKey);
    if (stored == null) return;

    final bookings = stored
        .map((item) => Stay.fromJson(jsonDecode(item) as Map<String, dynamic>))
        .where((stay) => !stay.id.startsWith('sample-'))
        .map(
          (stay) => Booking(
            hotelName: stay.hotel,
            address: stay.city,
            checkIn: stay.checkIn,
            checkOut: stay.checkOut,
            notes: stay.note,
            confirmationNumber: stay.confirmation,
            room: stay.room,
            guests: stay.guests,
            artwork: stay.artwork,
          ),
        )
        .toList();
    if (bookings.isNotEmpty) {
      await BookingDatabase.instance.insertBookings(bookings);
    }
    final removed = await preferences.remove(_legacyStorageKey);
    if (!removed) {
      throw StateError('Could not finish migrating saved bookings.');
    }
  }

  List<Booking> get _filteredBookings {
    final query = _searchController.text.trim().toLowerCase();
    return _bookings.where((booking) {
      if (booking.statusAt(DateTime.now()) != _selectedStatus) return false;
      return query.isEmpty ||
          booking.hotelName.toLowerCase().contains(query) ||
          booking.address.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) => a.checkIn.compareTo(b.checkIn));
  }

  Future<void> _addBooking() async {
    final booking = await Navigator.of(context).push<Booking>(
      MaterialPageRoute(builder: (_) => const BookingFormScreen()),
    );
    if (booking == null || !mounted) return;
    try {
      await BookingDatabase.instance.insertBooking(booking);
      await _loadBookings(showLoading: false);
      if (mounted) _showMessage('Booking saved.');
    } catch (error) {
      if (mounted) _showMessage('Could not save booking: $error');
    }
  }

  Future<void> _openBooking(Booking booking) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BookingDetailScreen(booking: booking),
      ),
    );
    if (!mounted) return;
    await _loadBookings(showLoading: false);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final bookings = _filteredBookings;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Staywise',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _loading || _loadError != null ? null : _addBooking,
            tooltip: 'Add booking',
            icon: const Icon(Icons.add_circle_outline),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading || _loadError != null ? null : _addBooking,
        backgroundColor: AppTheme.forest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add a booking'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR TRAVEL JOURNAL',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.forest,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Every stay, in one place.',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 17),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search hotel or address',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: BookingStatus.values.map((status) {
                        final selected = status == _selectedStatus;
                        final count = countBookingsByStatus(
                          _bookings,
                          status,
                          DateTime.now(),
                        );
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${_statusLabel(status)} ($count)'),
                            selected: selected,
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _selectedStatus = status),
                            selectedColor:
                                AppTheme.forest.withValues(alpha: 0.13),
                            labelStyle: TextStyle(
                              color: selected ? AppTheme.forest : AppTheme.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _loadError != null
                      ? _ErrorState(
                          message: _loadError!,
                          onRetry: _loadBookings,
                        )
                      : RefreshIndicator(
                          onRefresh: _loadBookings,
                          child: bookings.isEmpty
                              ? _EmptyState(
                                  hasAnyBookings: _bookings.isNotEmpty,
                                  hasSearch: _searchController.text.isNotEmpty,
                                  onAdd: _addBooking,
                                )
                              : ListView.builder(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 6, 20, 100),
                                  itemCount: bookings.length,
                                  itemBuilder: (context, index) => BookingCard(
                                    booking: bookings[index],
                                    onTap: () =>
                                        _openBooking(bookings[index]),
                                  ),
                                ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

String _statusLabel(BookingStatus status) => switch (status) {
      BookingStatus.upcoming => 'Upcoming',
      BookingStatus.current => 'Current',
      BookingStatus.past => 'Past',
    };

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasAnyBookings,
    required this.hasSearch,
    required this.onAdd,
  });

  final bool hasAnyBookings;
  final bool hasSearch;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final title = hasSearch
        ? 'No matching stays.'
        : hasAnyBookings
            ? 'Nothing in this collection yet.'
            : 'Your first stay starts here.';
    final message = hasSearch
        ? 'Try another hotel name or address.'
        : hasAnyBookings
            ? 'Choose another tab to see your other bookings.'
            : 'Save your hotel details and keep every trip close at hand.';

    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: constraints.maxHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppTheme.forest.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.luggage_outlined,
                      color: AppTheme.forest,
                      size: 31,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTheme.muted,
                      height: 1.5,
                    ),
                  ),
                  if (!hasAnyBookings && !hasSearch) ...[
                    const SizedBox(height: 18),
                    FilledButton.tonalIcon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add),
                      label: const Text('Add your first booking'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.storage_outlined, size: 38, color: AppTheme.muted),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              FilledButton.tonal(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
}
