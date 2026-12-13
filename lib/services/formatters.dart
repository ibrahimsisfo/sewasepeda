import '../models/booking.dart';

const List<String> _weekdays = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String formatRupiah(num value) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return '${negative ? '-' : ''}Rp $buffer';
}

String formatNumber(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String formatDateLong(DateTime date) {
  final weekday = _weekdays[(date.weekday - 1) % 7];
  final month = _months[(date.month - 1) % 12];
  return '$weekday, ${date.day} $month ${date.year}';
}

String formatDateShort(DateTime date) {
  final month = _months[(date.month - 1) % 12];
  return '${date.day.toString().padLeft(2, '0')} $month ${date.year}';
}

String formatDateNumeric(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String formatTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String formatSchedule(DateTime date) {
  return '${formatDateShort(date)} • ${formatTime(date)}';
}

String durationText(int duration, RentalUnit unit) {
  return '$duration ${unit.unitLabel}';
}

String paymentStatusLabel(bool paid) {
  return paid ? 'Sudah Dibayar' : 'Belum Dibayar';
}
