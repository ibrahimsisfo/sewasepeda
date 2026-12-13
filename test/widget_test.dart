import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nopal/app.dart';

void main() {
  testWidgets('Beranda BikeRent tampil dengan baik', (tester) async {
    await tester.pumpWidget(const BikeRentApp());
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.text('BikeRent'), findsWidgets);
    expect(find.text('Rekomendasi Populer'), findsOneWidget);
    expect(find.text('Cara Menyewa'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Navigasi bawah membuka daftar sepeda', (tester) async {
    await tester.pumpWidget(const BikeRentApp());
    await tester.pump(const Duration(milliseconds: 120));

    await tester.tap(find.text('Sepeda'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Daftar Sepeda'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
