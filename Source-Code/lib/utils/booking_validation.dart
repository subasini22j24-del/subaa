class BookingValidation {
  const BookingValidation._();

  static String? validateDates(DateTime? checkIn, DateTime? checkOut) {
    if (checkIn == null) return 'Choose a check-in date and time.';
    if (checkOut == null) return 'Choose a check-out date and time.';
    if (!checkOut.isAfter(checkIn)) {
      return 'Check-out must be after check-in.';
    }
    return null;
  }
}
