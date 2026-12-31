class Stay {
  const Stay({
    required this.id,
    required this.hotel,
    required this.city,
    required this.checkIn,
    required this.checkOut,
    required this.confirmation,
    required this.room,
    required this.guests,
    required this.note,
    required this.artwork,
  });

  final String id;
  final String hotel;
  final String city;
  final DateTime checkIn;
  final DateTime checkOut;
  final String confirmation;
  final String room;
  final int guests;
  final String note;
  final int artwork;

  int get nights => checkOut.difference(checkIn).inDays;

  bool get isUpcoming {
    final now = DateTime.now();
    return !checkOut.isBefore(DateTime(now.year, now.month, now.day));
  }

  Map<String, Object> toJson() => {
        'id': id,
        'hotel': hotel,
        'city': city,
        'checkIn': checkIn.toIso8601String(),
        'checkOut': checkOut.toIso8601String(),
        'confirmation': confirmation,
        'room': room,
        'guests': guests,
        'note': note,
        'artwork': artwork,
      };

  factory Stay.fromJson(Map<String, dynamic> json) => Stay(
        id: json['id'] as String,
        hotel: json['hotel'] as String,
        city: json['city'] as String,
        checkIn: DateTime.parse(json['checkIn'] as String),
        checkOut: DateTime.parse(json['checkOut'] as String),
        confirmation: json['confirmation'] as String,
        room: json['room'] as String,
        guests: json['guests'] as int,
        note: json['note'] as String,
        artwork: json['artwork'] as int,
      );
}
