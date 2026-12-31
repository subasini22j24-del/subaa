enum BookingStatus { upcoming, current, past }

class Booking {
  const Booking({
    this.id,
    required this.hotelName,
    required this.address,
    required this.checkIn,
    required this.checkOut,
    this.notes = '',
    this.confirmationNumber = '',
    this.room = '',
    this.guests = 1,
    this.artwork = 0,
  });

  final int? id;
  final String hotelName;
  final String address;
  final DateTime checkIn;
  final DateTime checkOut;
  final String notes;
  final String confirmationNumber;
  final String room;
  final int guests;
  final int artwork;

  int get nights {
    final arrival = DateTime(checkIn.year, checkIn.month, checkIn.day);
    final departure = DateTime(checkOut.year, checkOut.month, checkOut.day);
    return departure.difference(arrival).inDays;
  }

  BookingStatus statusAt(DateTime now) {
    if (now.isBefore(checkIn)) return BookingStatus.upcoming;
    if (now.isBefore(checkOut)) return BookingStatus.current;
    return BookingStatus.past;
  }

  Booking withId(int newId) => Booking(
        id: newId,
        hotelName: hotelName,
        address: address,
        checkIn: checkIn,
        checkOut: checkOut,
        notes: notes,
        confirmationNumber: confirmationNumber,
        room: room,
        guests: guests,
        artwork: artwork,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'hotel_name': hotelName,
        'address': address,
        'check_in': checkIn.toIso8601String(),
        'check_out': checkOut.toIso8601String(),
        'notes': notes,
        'confirmation_number': confirmationNumber,
        'room': room,
        'guests': guests,
        'artwork': artwork,
      };

  factory Booking.fromMap(Map<String, Object?> map) => Booking(
        id: map['id'] as int?,
        hotelName: map['hotel_name'] as String,
        address: map['address'] as String,
        checkIn: DateTime.parse(map['check_in'] as String),
        checkOut: DateTime.parse(map['check_out'] as String),
        notes: map['notes'] as String? ?? '',
        confirmationNumber: map['confirmation_number'] as String? ?? '',
        room: map['room'] as String? ?? '',
        guests: map['guests'] as int? ?? 1,
        artwork: map['artwork'] as int? ?? 0,
      );
}
