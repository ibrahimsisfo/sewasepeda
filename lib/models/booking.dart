import 'package:material_ui/material_ui.dart';

import 'bike.dart';

enum RentalUnit {
  hourly('Per Jam', 'jam'),
  daily('Per Hari', 'hari');

  const RentalUnit(this.label, this.unitLabel);

  final String label;
  final String unitLabel;
}

enum BookingStatus {
  waitingConfirmation('Menunggu Konfirmasi', Icons.hourglass_top_rounded),
  active('Aktif', Icons.play_circle_fill_rounded),
  completed('Selesai', Icons.check_circle_rounded),
  cancelled('Dibatalkan', Icons.cancel_rounded);

  const BookingStatus(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum PaymentMethod {
  bankTransfer(
    'Transfer Bank',
    'BCA, BNI, Mandiri',
    Icons.account_balance_rounded,
  ),
  eWallet('E-Wallet', 'GoPay, OVO, Dana', Icons.account_balance_wallet_rounded),
  qris('QRIS', 'Scan semua aplikasi', Icons.qr_code_2_rounded),
  cash('Bayar di Tempat', 'Bayar saat pengambilan', Icons.payments_rounded);

  const PaymentMethod(this.label, this.description, this.icon);

  final String label;
  final String description;
  final IconData icon;
}

class BookingDraft {
  const BookingDraft({
    required this.bike,
    required this.renterName,
    required this.phone,
    required this.address,
    required this.start,
    required this.end,
    required this.unit,
    required this.duration,
    required this.basePrice,
    required this.pickupLocation,
    required this.returnLocation,
    required this.adminFee,
    required this.insuranceFee,
    required this.paymentMethod,
  });

  final Bike bike;
  final String renterName;
  final String phone;
  final String address;
  final DateTime start;
  final DateTime end;
  final RentalUnit unit;
  final int duration;
  final int basePrice;
  final String pickupLocation;
  final String returnLocation;
  final int adminFee;
  final int insuranceFee;
  final PaymentMethod paymentMethod;

  int get additionalFee => adminFee + insuranceFee;

  int get total => basePrice + additionalFee;
}

class Booking {
  const Booking({
    required this.code,
    required this.bike,
    required this.renterName,
    required this.phone,
    required this.address,
    required this.start,
    required this.end,
    required this.unit,
    required this.duration,
    required this.basePrice,
    required this.pickupLocation,
    required this.returnLocation,
    required this.adminFee,
    required this.insuranceFee,
    required this.paymentMethod,
    required this.status,
    required this.paid,
    required this.createdAt,
  });

  final String code;
  final Bike bike;
  final String renterName;
  final String phone;
  final String address;
  final DateTime start;
  final DateTime end;
  final RentalUnit unit;
  final int duration;
  final int basePrice;
  final String pickupLocation;
  final String returnLocation;
  final int adminFee;
  final int insuranceFee;
  final PaymentMethod paymentMethod;
  final BookingStatus status;
  final bool paid;
  final DateTime createdAt;

  int get additionalFee => adminFee + insuranceFee;

  int get total => basePrice + additionalFee;

  bool get canCancel => status == BookingStatus.waitingConfirmation;

  Booking copyWith({BookingStatus? status, bool? paid}) {
    return Booking(
      code: code,
      bike: bike,
      renterName: renterName,
      phone: phone,
      address: address,
      start: start,
      end: end,
      unit: unit,
      duration: duration,
      basePrice: basePrice,
      pickupLocation: pickupLocation,
      returnLocation: returnLocation,
      adminFee: adminFee,
      insuranceFee: insuranceFee,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      paid: paid ?? this.paid,
      createdAt: createdAt,
    );
  }
}
