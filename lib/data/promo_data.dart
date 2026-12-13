import '../models/promo.dart';

const List<Promo> promoList = [
  Promo(
    id: 'promo-trail',
    title: 'Diskon 30% Sewa Harian',
    subtitle: 'Gas petualanganmu di jalur favorit dengan harga spesial.',
    code: 'TRAIL30',
    imageAsset: 'assets/images/promo_trail.jpg',
    badge: 'PALING POPULER',
    validUntil: 'Berlaku s/d 31 Des 2026',
  ),
  Promo(
    id: 'promo-race',
    title: 'Gratis 1 Jam Pertama',
    subtitle: 'Coba sepeda balap premium tanpa biaya tambahan.',
    code: 'GOWES15',
    imageAsset: 'assets/images/promo_race.jpg',
    badge: 'PROMO BARU',
    validUntil: 'Berlaku s/d 15 Jan 2027',
  ),
  Promo(
    id: 'promo-city',
    title: 'Weekend Ride Deal',
    subtitle: 'Sewa 2 hari, dapatkan potongan Rp 25.000.',
    code: 'WEEKEND20',
    imageAsset: 'assets/images/promo_city.jpg',
    badge: 'AKHIR PEKAN',
    validUntil: 'Setiap Sabtu & Minggu',
  ),
];
