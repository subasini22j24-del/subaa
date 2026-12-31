import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../utils/booking_validation.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, this.booking});

  final Booking? booking;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _hotelName;
  late final TextEditingController _address;
  late final TextEditingController _notes;
  late final TextEditingController _confirmation;
  late final TextEditingController _room;
  DateTime? _checkIn;
  DateTime? _checkOut;
  String? _dateError;
  int _guests = 1;

  @override
  void initState() {
    super.initState();
    final booking = widget.booking;
    _hotelName = TextEditingController(text: booking?.hotelName ?? '');
    _address = TextEditingController(text: booking?.address ?? '');
    _notes = TextEditingController(text: booking?.notes ?? '');
    _confirmation =
        TextEditingController(text: booking?.confirmationNumber ?? '');
    _room = TextEditingController(text: booking?.room ?? '');
    _checkIn = booking?.checkIn;
    _checkOut = booking?.checkOut;
    _guests = booking?.guests ?? 1;
  }

  @override
  void dispose() {
    _hotelName.dispose();
    _address.dispose();
    _notes.dispose();
    _confirmation.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDateTime(DateTime? current) async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 20),
    );
    if (selectedDate == null || !mounted) return null;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current ?? now),
    );
    if (selectedTime == null) return null;
    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
  }

  Future<void> _chooseCheckIn() async {
    final value = await _pickDateTime(_checkIn);
    if (value != null) {
      setState(() {
        _checkIn = value;
        _dateError = null;
      });
    }
  }

  Future<void> _chooseCheckOut() async {
    final value = await _pickDateTime(_checkOut);
    if (value != null) {
      setState(() {
        _checkOut = value;
        _dateError = null;
      });
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final dateError = BookingValidation.validateDates(_checkIn, _checkOut);
    if (dateError != null) {
      setState(() => _dateError = dateError);
      return;
    }
    Navigator.of(context).pop(
      Booking(
        id: widget.booking?.id,
        hotelName: _hotelName.text.trim(),
        address: _address.text.trim(),
        checkIn: _checkIn!,
        checkOut: _checkOut!,
        notes: _notes.text.trim(),
        confirmationNumber: _confirmation.text.trim(),
        room: _room.text.trim(),
        guests: _guests,
        artwork: widget.booking?.artwork ?? DateTime.now().millisecond % 3,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.booking != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit booking' : 'Add a booking'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              'THE DETAILS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.forest,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _hotelName,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Hotel name',
                prefixIcon: Icon(Icons.hotel_outlined),
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _address,
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Hotel address',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 20),
            _DateTimeButton(
              label: 'Check-in',
              value: _checkIn,
              onPressed: _chooseCheckIn,
            ),
            const SizedBox(height: 10),
            _DateTimeButton(
              label: 'Check-out',
              value: _checkOut,
              onPressed: _chooseCheckOut,
            ),
            if (_dateError != null) ...[
              const SizedBox(height: 8),
              Text(
                _dateError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 20),
            TextFormField(
              controller: _confirmation,
              decoration: const InputDecoration(
                labelText: 'Confirmation number (optional)',
                prefixIcon: Icon(Icons.confirmation_number_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _room,
              decoration: const InputDecoration(
                labelText: 'Room details (optional)',
                prefixIcon: Icon(Icons.bed_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.people_outline, color: AppTheme.muted),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Guests',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  onPressed:
                      _guests > 1 ? () => setState(() => _guests--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_guests'),
                IconButton(
                  onPressed:
                      _guests < 12 ? () => setState(() => _guests++) : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.sticky_note_2_outlined),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _submit,
              icon: Icon(editing ? Icons.check_rounded : Icons.add_rounded),
              label: Text(editing ? 'Save changes' : 'Save booking'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.forest,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String? _requiredValidator(String? value) =>
    value == null || value.trim().isEmpty ? 'This field is required.' : null;

class _DateTimeButton extends StatelessWidget {
  const _DateTimeButton({
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final formatted = value == null
        ? 'Select date and time'
        : DateFormat('EEE, MMM d · h:mm a').format(value!);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.ink,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        side: const BorderSide(color: Color(0xFFD8DED7)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_outlined, color: AppTheme.forest),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 9,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatted,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppTheme.muted),
        ],
      ),
    );
  }
}
