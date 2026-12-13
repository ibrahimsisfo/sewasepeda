import '../models/bike.dart';
import '../models/booking.dart';

class BookingService {
  BookingService._();

  static DateTime defaultStart() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1, 9);
  }

  static DateTime defaultEnd(DateTime start) {
    return start.add(const Duration(hours: 3));
  }

  static int calculateDuration(DateTime start, DateTime end, RentalUnit unit) {
    final minutes = end.difference(start).inMinutes;
    if (minutes <= 0) return 0;
    if (unit == RentalUnit.hourly) {
      return (minutes / 60).ceil();
    }
    return (minutes / (60 * 24)).ceil();
  }

  static int calculateBasePrice(Bike bike, int duration, RentalUnit unit) {
    if (duration <= 0) return 0;
    final rate = unit == RentalUnit.hourly
        ? bike.pricePerHour
        : bike.pricePerDay;
    return rate * duration;
  }

  static String generateCode({Iterable<String> existingCodes = const []}) {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = DateTime.now();
    final now = DateTime.now();
    final datePart =
        '${now.day.toString().padLeft(2, '0')}${now.month.toString().padLeft(2, '0')}${now.year.toString().substring(2)}';
    for (var attempt = 0; attempt < 30; attempt++) {
      final seed = random.microsecondsSinceEpoch + attempt * 7919;
      final buffer = StringBuffer();
      var value = seed;
      for (var i = 0; i < 4; i++) {
        value = value * 1103515245 + 12345;
        final normalized = value.abs();
        buffer.write(alphabet[normalized % alphabet.length]);
      }
      final candidate = 'BR-$datePart-$buffer';
      if (!existingCodes.contains(candidate)) {
        return candidate;
      }
    }
    return 'BR-$datePart-${now.millisecondsSinceEpoch % 10000}';
  }
}
