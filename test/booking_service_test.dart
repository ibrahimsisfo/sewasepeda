import 'package:flutter_test/flutter_test.dart';

import 'package:nopal/data/bike_data.dart';
import 'package:nopal/models/booking.dart';
import 'package:nopal/services/booking_service.dart';
import 'package:nopal/services/formatters.dart';

void main() {
  group('Perhitungan biaya sewa', () {
    test('durasi per jam dibulatkan ke atas', () {
      final start = DateTime(2026, 12, 10, 9, 0);
      final end = DateTime(2026, 12, 10, 11, 10);
      expect(
        BookingService.calculateDuration(start, end, RentalUnit.hourly),
        3,
      );
      expect(
        BookingService.calculateBasePrice(
          bikeById('mtb-green'),
          3,
          RentalUnit.hourly,
        ),
        75000,
      );
    });

    test('durasi per hari dihitung dari total jam', () {
      final start = DateTime(2026, 12, 10, 9, 0);
      final end = DateTime(2026, 12, 11, 10, 0);
      expect(BookingService.calculateDuration(start, end, RentalUnit.daily), 2);
    });

    test('format rupiah memakai pemisah ribuan', () {
      expect(formatRupiah(120000), 'Rp 120.000');
      expect(formatRupiah(2500), 'Rp 2.500');
    });
  });

  test('kode booking memiliki format yang unik', () {
    final code = BookingService.generateCode(
      existingCodes: const ['BR-101226-AAAA'],
    );
    expect(code.startsWith('BR-'), isTrue);
    expect(code.length, greaterThan(10));
    expect(code, isNot('BR-101226-AAAA'));
  });
}
