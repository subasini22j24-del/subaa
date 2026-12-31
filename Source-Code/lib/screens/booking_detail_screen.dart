import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/booking.dart';
import '../services/booking_database.dart';
import '../theme/app_theme.dart';
import 'booking_form_screen.dart';

class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen({super.key, required this.booking});

  final Booking booking;

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late Booking _booking = widget.booking;
  bool _busy = false;

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<Booking>(
      MaterialPageRoute(
        builder: (_) => BookingFormScreen(booking: _booking),
      ),
    );
    if (updated == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await BookingDatabase.instance.updateBooking(updated);
      if (!mounted) return;
      setState(() {
        _booking = updated;
        _busy = false;
      });
      _showMessage('Booking updated.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage('Could not update booking: $error');
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this booking?'),
        content: const Text('This booking and its notes will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep booking'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final id = _booking.id;
    if (id == null) {
      _showMessage('This booking has no database ID and cannot be deleted.');
      return;
    }
    setState(() => _busy = true);
    try {
      await BookingDatabase.instance.deleteBooking(id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage('Could not delete booking: $error');
    }
  }

  Future<void> _copyAddress() async {
    try {
      await Clipboard.setData(ClipboardData(text: _booking.address));
      if (mounted) _showMessage('Address copied.');
    } catch (error) {
      if (mounted) _showMessage('Could not copy address: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final status = _booking.statusAt(DateTime.now());
    final formatter = DateFormat('EEEE, MMMM d, y · h:mm a');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking summary'),
        actions: [
          IconButton(
            onPressed: _busy ? null : _edit,
            tooltip: 'Edit booking',
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') _delete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete booking'),
              ),
            ],
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF638773), Color(0xFF315C4C)],
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.hotel_class_rounded,
                  color: Colors.white,
                  size: 60,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _booking.hotelName,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined,
                    color: AppTheme.forest, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _booking.address,
                    style: const TextStyle(
                      color: AppTheme.muted,
                      height: 1.4,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _copyAddress,
                  tooltip: 'Copy address',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.copy_all_outlined),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _DetailTile(
              icon: Icons.schedule_outlined,
              title: 'Check-in',
              value: formatter.format(_booking.checkIn),
            ),
            _DetailTile(
              icon: Icons.event_available_outlined,
              title: 'Check-out',
              value: formatter.format(_booking.checkOut),
            ),
            _DetailTile(
              icon: Icons.nights_stay_outlined,
              title: 'Length of stay',
              value:
                  '${_booking.nights} ${_booking.nights == 1 ? 'night' : 'nights'}',
            ),
            _DetailTile(
              icon: Icons.trip_origin,
              title: 'Status',
              value: switch (status) {
                BookingStatus.upcoming => 'Upcoming',
                BookingStatus.current => 'Current',
                BookingStatus.past => 'Past stay',
              },
            ),
            if (_booking.room.isNotEmpty)
              _DetailTile(
                icon: Icons.bed_outlined,
                title: 'Room',
                value: _booking.room,
              ),
            _DetailTile(
              icon: Icons.people_outline,
              title: 'Guests',
              value: '${_booking.guests}',
            ),
            if (_booking.confirmationNumber.isNotEmpty)
              _DetailTile(
                icon: Icons.confirmation_number_outlined,
                title: 'Confirmation number',
                value: _booking.confirmationNumber,
              ),
            if (_booking.notes.isNotEmpty)
              _DetailTile(
                icon: Icons.sticky_note_2_outlined,
                title: 'Notes',
                value: _booking.notes,
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _delete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete booking'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppTheme.forest),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
