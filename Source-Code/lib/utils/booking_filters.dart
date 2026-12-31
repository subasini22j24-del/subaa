import '../models/booking.dart';

int countBookingsByStatus(
  Iterable<Booking> bookings,
  BookingStatus status,
  DateTime now,
) =>
    bookings.where((booking) => booking.statusAt(now) == status).length;
