import 'package:flutter/foundation.dart';

import '../data/app_data.dart';
import '../data/bike_data.dart';
import '../data/promo_data.dart';
import '../models/app_notification.dart';
import '../models/bike.dart';
import '../models/booking.dart';
import '../models/user_profile.dart';
import '../services/booking_service.dart';

enum BikeSort {
  popular('Paling Populer'),
  priceLow('Harga Terendah'),
  priceHigh('Harga Tertinggi'),
  rating('Rating Tertinggi');

  const BikeSort(this.label);

  final String label;
}

class AppState extends ChangeNotifier {
  AppState() {
    _seedDemoData();
  }

  static const double maxFilterPrice = 60000;

  UserProfile _user = const UserProfile(
    name: 'Naufal Akbar',
    email: 'naufal.akbar@email.com',
    phone: '081234567890',
    address: 'Jl. Cikini Raya No. 24, Jakarta Pusat',
    memberSince: 'Agustus 2025',
  );

  UserProfile get user => _user;

  final Set<String> _favoriteIds = <String>{};
  final List<Booking> _bookings = <Booking>[];
  List<AppNotification> _notifications = <AppNotification>[];

  int _activeTab = 0;
  int get activeTab => _activeTab;

  BikeCategory? _categoryFilter;
  BikeCategory? get categoryFilter => _categoryFilter;

  String _query = '';
  String get query => _query;

  double _minPrice = 0;
  double get minPrice => _minPrice;

  double _maxPrice = maxFilterPrice;
  double get maxPrice => _maxPrice;

  BikeSort _sort = BikeSort.popular;
  BikeSort get sort => _sort;

  bool _isLoggedIn = true;
  bool get isLoggedIn => _isLoggedIn;

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  bool _promoNotifications = true;
  bool get promoNotifications => _promoNotifications;

  bool _soundEnabled = true;
  bool get soundEnabled => _soundEnabled;

  List<Booking> get bookings => List.unmodifiable(_bookings);

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotifications =>
      _notifications.where((item) => !item.read).length;

  List<String> get favoriteIds => List.unmodifiable(_favoriteIds.toList());

  List<Bike> get favoriteBikes =>
      bikeCatalog.where((bike) => _favoriteIds.contains(bike.id)).toList();

  int get favoritesCount => _favoriteIds.length;

  List<Booking> get activeBookings => _bookings
      .where((booking) => booking.status == BookingStatus.active)
      .toList();

  List<Booking> get waitingBookings => _bookings
      .where((booking) => booking.status == BookingStatus.waitingConfirmation)
      .toList();

  List<Booking> get completedBookings => _bookings
      .where((booking) => booking.status == BookingStatus.completed)
      .toList();

  List<Booking> get cancelledBookings => _bookings
      .where((booking) => booking.status == BookingStatus.cancelled)
      .toList();

  int get totalSpent {
    return _bookings
        .where(
          (booking) =>
              booking.paid && booking.status != BookingStatus.cancelled,
        )
        .fold(0, (sum, booking) => sum + booking.total);
  }

  List<Bike> get filteredBikes {
    final query = _query.trim().toLowerCase();
    final result = bikeCatalog.where((bike) {
      final matchesQuery =
          query.isEmpty ||
          bike.name.toLowerCase().contains(query) ||
          bike.category.label.toLowerCase().contains(query) ||
          bike.tagline.toLowerCase().contains(query);
      final matchesCategory =
          _categoryFilter == null || bike.category == _categoryFilter;
      final matchesPrice =
          bike.pricePerHour >= _minPrice && bike.pricePerHour <= _maxPrice;
      return matchesQuery && matchesCategory && matchesPrice;
    }).toList();

    switch (_sort) {
      case BikeSort.popular:
        result.sort((a, b) {
          if (a.popular != b.popular) {
            return a.popular ? -1 : 1;
          }
          return b.rating.compareTo(a.rating);
        });
        break;
      case BikeSort.priceLow:
        result.sort((a, b) => a.pricePerHour.compareTo(b.pricePerHour));
        break;
      case BikeSort.priceHigh:
        result.sort((a, b) => b.pricePerHour.compareTo(a.pricePerHour));
        break;
      case BikeSort.rating:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
    return result;
  }

  void setActiveTab(int index) {
    if (_activeTab == index) return;
    _activeTab = index;
    notifyListeners();
  }

  void setCategoryFilter(BikeCategory? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  void setPriceRange(double min, double max) {
    _minPrice = min;
    _maxPrice = max;
    notifyListeners();
  }

  void setSort(BikeSort sort) {
    _sort = sort;
    notifyListeners();
  }

  void resetFilters() {
    _categoryFilter = null;
    _query = '';
    _minPrice = 0;
    _maxPrice = maxFilterPrice;
    _sort = BikeSort.popular;
    notifyListeners();
  }

  bool isFavorite(String bikeId) => _favoriteIds.contains(bikeId);

  bool toggleFavorite(String bikeId) {
    final added = _favoriteIds.add(bikeId);
    if (!added) {
      _favoriteIds.remove(bikeId);
    }
    notifyListeners();
    return added;
  }

  void updateProfile(UserProfile profile) {
    _user = profile;
    notifyListeners();
  }

  void addBookingNotification(Booking booking) {
    _notifications = [
      AppNotification(
        id: 'notif-${booking.code}',
        title: 'Pesanan ${booking.code} berhasil dibuat',
        message:
            'Pesanan ${booking.bike.name} sedang menunggu konfirmasi. Tunjukkan kode booking saat pengambilan.',
        timeLabel: 'Baru saja',
        type: NotificationType.order,
      ),
      ..._notifications,
    ];
    notifyListeners();
  }

  Booking placeBooking(BookingDraft draft) {
    final code = BookingService.generateCode(
      existingCodes: _bookings.map((booking) => booking.code),
    );
    final booking = Booking(
      code: code,
      bike: draft.bike,
      renterName: draft.renterName,
      phone: draft.phone,
      address: draft.address,
      start: draft.start,
      end: draft.end,
      unit: draft.unit,
      duration: draft.duration,
      basePrice: draft.basePrice,
      pickupLocation: draft.pickupLocation,
      returnLocation: draft.returnLocation,
      adminFee: draft.adminFee,
      insuranceFee: draft.insuranceFee,
      paymentMethod: draft.paymentMethod,
      status: BookingStatus.waitingConfirmation,
      paid: true,
      createdAt: DateTime.now(),
    );
    _bookings.insert(0, booking);
    addBookingNotification(booking);
    return booking;
  }

  bool cancelBooking(String code) {
    final index = _bookings.indexWhere((booking) => booking.code == code);
    if (index == -1) return false;
    final booking = _bookings[index];
    if (!booking.canCancel) return false;
    _bookings[index] = booking.copyWith(status: BookingStatus.cancelled);
    _notifications = [
      AppNotification(
        id: 'notif-cancel-${booking.code}-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Pesanan ${booking.code} dibatalkan',
        message:
            'Pesanan ${booking.bike.name} telah dibatalkan. Silakan buat pesanan baru jika masih membutuhkan sepeda.',
        timeLabel: 'Baru saja',
        type: NotificationType.info,
      ),
      ..._notifications,
    ];
    notifyListeners();
    return true;
  }

  Booking? bookingByCode(String code) {
    for (final booking in _bookings) {
      if (booking.code == code) return booking;
    }
    return null;
  }

  void markAllNotificationsRead() {
    _notifications = _notifications.map((item) => item.markRead()).toList();
    notifyListeners();
  }

  void markNotificationRead(String id) {
    var changed = false;
    _notifications = _notifications.map((item) {
      if (item.id == id && !item.read) {
        changed = true;
        return item.markRead();
      }
      return item;
    }).toList();
    if (changed) notifyListeners();
  }

  void updatePreferences({
    bool? notificationsEnabled,
    bool? promoNotifications,
    bool? soundEnabled,
  }) {
    _notificationsEnabled = notificationsEnabled ?? _notificationsEnabled;
    _promoNotifications = promoNotifications ?? _promoNotifications;
    _soundEnabled = soundEnabled ?? _soundEnabled;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _activeTab = 0;
    notifyListeners();
  }

  void login() {
    _isLoggedIn = true;
    _activeTab = 0;
    notifyListeners();
  }

  void _seedDemoData() {
    final now = DateTime.now();
    final mtb = bikeById('mtb-green');
    final road = bikeById('road-aero');
    final city = bikeById('city-cruise');
    final folding = bikeById('fold-urban');

    _favoriteIds.addAll(['mtb-green', 'road-aero']);

    _bookings.addAll([
      Booking(
        code: 'BR-101226-K7P2',
        bike: mtb,
        renterName: _user.name,
        phone: _user.phone,
        address: _user.address,
        start: DateTime(now.year, now.month, now.day + 1, 9),
        end: DateTime(now.year, now.month, now.day + 1, 12),
        unit: RentalUnit.hourly,
        duration: 3,
        basePrice: mtb.pricePerHour * 3,
        pickupLocation: rentalLocations.first,
        returnLocation: rentalLocations.first,
        adminFee: 2500,
        insuranceFee: 5000,
        paymentMethod: PaymentMethod.eWallet,
        status: BookingStatus.waitingConfirmation,
        paid: true,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      Booking(
        code: 'BR-091226-A3X9',
        bike: road,
        renterName: _user.name,
        phone: _user.phone,
        address: _user.address,
        start: now.subtract(const Duration(hours: 2)),
        end: now.add(const Duration(hours: 4)),
        unit: RentalUnit.hourly,
        duration: 6,
        basePrice: road.pricePerHour * 6,
        pickupLocation: rentalLocations[3],
        returnLocation: rentalLocations[3],
        adminFee: 2500,
        insuranceFee: 5000,
        paymentMethod: PaymentMethod.qris,
        status: BookingStatus.active,
        paid: true,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      Booking(
        code: 'BR-201126-C8M4',
        bike: city,
        renterName: _user.name,
        phone: _user.phone,
        address: _user.address,
        start: now.subtract(const Duration(days: 14, hours: 3)),
        end: now.subtract(const Duration(days: 14)),
        unit: RentalUnit.hourly,
        duration: 3,
        basePrice: city.pricePerHour * 3,
        pickupLocation: rentalLocations[1],
        returnLocation: rentalLocations[1],
        adminFee: 2500,
        insuranceFee: 0,
        paymentMethod: PaymentMethod.bankTransfer,
        status: BookingStatus.completed,
        paid: true,
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      Booking(
        code: 'BR-281126-D2N6',
        bike: folding,
        renterName: _user.name,
        phone: _user.phone,
        address: _user.address,
        start: DateTime(now.year, now.month, now.day + 5, 10),
        end: DateTime(now.year, now.month, now.day + 6, 10),
        unit: RentalUnit.daily,
        duration: 1,
        basePrice: folding.pricePerDay,
        pickupLocation: rentalLocations[2],
        returnLocation: rentalLocations[2],
        adminFee: 2500,
        insuranceFee: 0,
        paymentMethod: PaymentMethod.bankTransfer,
        status: BookingStatus.cancelled,
        paid: false,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ]);

    _notifications = [
      AppNotification(
        id: 'notif-promo',
        title: 'Promo akhir pekan sudah aktif',
        message:
            'Gunakan kode ${promoList.first.code} untuk diskon 30% sewa harian.',
        timeLabel: '10 menit lalu',
        type: NotificationType.promo,
      ),
      const AppNotification(
        id: 'notif-order',
        title: 'Pesanan menunggu konfirmasi',
        message: 'Pesanan BR-101226-K7P2 sedang diproses oleh tim BikeRent.',
        timeLabel: '2 jam lalu',
        type: NotificationType.order,
      ),
      const AppNotification(
        id: 'notif-welcome',
        title: 'Selamat datang di BikeRent',
        message:
            'Jelajahi katalog sepeda terbaik dan mulai perjalananmu hari ini.',
        timeLabel: '1 hari lalu',
        type: NotificationType.info,
        read: true,
      ),
    ];
  }
}
