import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_stay_organizer/models/booking.dart';
import 'package:hotel_stay_organizer/utils/booking_filters.dart';
import 'package:hotel_stay_organizer/utils/booking_validation.dart';

void main() {
  group('Booking', () {
    final arrival = DateTime(2026, 12, 31, 16);
    final departure = DateTime(2027, 1, 2, 11);

    test('serializes every persisted field', () {
      final booking = Booking(
        id: 7,
        hotelName: 'Harbor House',
        address: '14 Seaview Road',
        checkIn: arrival,
        checkOut: departure,
        notes: 'Quiet room, please',
        confirmationNumber: 'HH-73',
        room: 'King suite',
        guests: 2,
        artwork: 1,
      );

      expect(Booking.fromMap(booking.toMap()).toMap(), booking.toMap());
    });

    test('counts hotel nights by calendar day', () {
      final booking = Booking(
        hotelName: 'Harbor House',
        address: '14 Seaview Road',
        checkIn: arrival,
        checkOut: departure,
      );

      expect(booking.nights, 2);
    });

    test('classifies booking at arrival and checkout boundaries', () {
      final booking = Booking(
        hotelName: 'Harbor House',
        address: '14 Seaview Road',
        checkIn: arrival,
        checkOut: departure,
      );

      expect(
        booking.statusAt(arrival.subtract(const Duration(minutes: 1))),
        BookingStatus.upcoming,
      );
      expect(booking.statusAt(arrival), BookingStatus.current);
      expect(
        booking.statusAt(departure),
        BookingStatus.past,
      );
    });
  });

  group('BookingValidation.validateDates', () {
    final arrival = DateTime(2026, 12, 31, 16);

    test('requires both date and time values', () {
      expect(BookingValidation.validateDates(null, null), isNotNull);
      expect(
        BookingValidation.validateDates(arrival, null),
        'Choose a check-out date and time.',
      );
    });

    test('rejects equal and earlier check-out values', () {
      expect(
        BookingValidation.validateDates(arrival, arrival),
        'Check-out must be after check-in.',
      );
      expect(
        BookingValidation.validateDates(
          arrival,
          arrival.subtract(const Duration(minutes: 1)),
        ),
        'Check-out must be after check-in.',
      );
    });

    test('accepts a later check-out value', () {
      expect(
        BookingValidation.validateDates(
          arrival,
          arrival.add(const Duration(days: 1)),
        ),
        isNull,
      );
    });
  });

  test('counts bookings by upcoming, current, and past status', () {
    final now = DateTime(2026, 12, 31, 16);
    final bookings = [
      Booking(
        hotelName: 'Future stay',
        address: '1 Future Lane',
        checkIn: now.add(const Duration(days: 1)),
        checkOut: now.add(const Duration(days: 2)),
      ),
      Booking(
        hotelName: 'Current stay',
        address: '2 Present Lane',
        checkIn: now.subtract(const Duration(hours: 1)),
        checkOut: now.add(const Duration(hours: 1)),
      ),
      Booking(
        hotelName: 'Past stay',
        address: '3 Memory Lane',
        checkIn: now.subtract(const Duration(days: 2)),
        checkOut: now.subtract(const Duration(days: 1)),
      ),
    ];

    expect(countBookingsByStatus(bookings, BookingStatus.upcoming, now), 1);
    expect(countBookingsByStatus(bookings, BookingStatus.current, now), 1);
    expect(countBookingsByStatus(bookings, BookingStatus.past, now), 1);
  });
}
