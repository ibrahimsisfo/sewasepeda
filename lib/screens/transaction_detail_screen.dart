import 'package:material_ui/material_ui.dart';

import '../models/booking.dart';
import '../services/formatters.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/bike_image.dart';
import '../widgets/status_chip.dart';
import 'help_screen.dart';

class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({super.key, required this.code});

  final String code;

  Future<void> _cancel(BuildContext context, Booking booking) async {
    final state = AppStateScope.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text('Batalkan pesanan?'),
          content: Text(
            'Pesanan ${booking.code} akan dibatalkan. Tindakan ini tidak dapat diurungkan.',
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Kembali'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                minimumSize: const Size(0, 44),
              ),
              child: const Text('Batalkan'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    final success = state.cancelBooking(booking.code);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Pesanan ${booking.code} berhasil dibatalkan'
              : 'Pesanan tidak dapat dibatalkan',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final booking = state.bookingByCode(code);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: booking == null
          ? const Center(child: Text('Pesanan tidak ditemukan'))
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatusHeader(booking: booking),
                      const SizedBox(height: 14),
                      _BikeCard(booking: booking),
                      const SizedBox(height: 14),
                      _InfoCard(
                        title: 'Informasi Penyewa',
                        icon: Icons.person_rounded,
                        rows: [
                          ('Nama', booking.renterName),
                          ('Telepon', booking.phone),
                          ('Alamat', booking.address),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _InfoCard(
                        title: 'Jadwal & Lokasi',
                        icon: Icons.event_rounded,
                        rows: [
                          ('Mulai', formatSchedule(booking.start)),
                          ('Pengembalian', formatSchedule(booking.end)),
                          (
                            'Durasi',
                            durationText(booking.duration, booking.unit),
                          ),
                          ('Pengambilan', booking.pickupLocation),
                          ('Pengembalian', booking.returnLocation),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _PaymentCard(booking: booking),
                      const SizedBox(height: 14),
                      _Timeline(booking: booking),
                      if (booking.canCancel) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _cancel(context, booking),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.danger,
                            ),
                            icon: const Icon(Icons.cancel_rounded, size: 18),
                            label: const Text('Batalkan Pesanan'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.support_agent_rounded,
                              color: AppColors.primaryDark,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Butuh bantuan?',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Tim BikeRent siap membantu pesananmu.',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const HelpScreen(),
                                  ),
                                );
                              },
                              child: const Text('Hubungi'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDeep, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(status: booking.status, compact: true),
              const Spacer(),
              PaymentStatusChip(paid: booking.paid),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'KODE BOOKING',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            booking.code,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Dibuat pada ${formatDateLong(booking.createdAt)} • ${formatTime(booking.createdAt)}',
            style: const TextStyle(color: Colors.white70, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class _BikeCard extends StatelessWidget {
  const _BikeCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 70,
              height: 70,
              child: BikeImage(bike: booking.bike),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.bike.name,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  booking.bike.category.label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${formatRupiah(booking.bike.pricePerHour)}/jam • ${formatRupiah(booking.bike.pricePerDay)}/hari',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.icon,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: AppColors.primaryDark),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < rows.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 100,
                  child: Text(
                    rows[i].$1,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    rows[i].$2,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
            if (i != rows.length - 1) const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.receipt_long_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              SizedBox(width: 7),
              Text(
                'Rincian Pembayaran',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _Row(
            label: 'Sewa ${durationText(booking.duration, booking.unit)}',
            value: formatRupiah(booking.basePrice),
          ),
          const SizedBox(height: 8),
          _Row(label: 'Biaya layanan', value: formatRupiah(booking.adminFee)),
          if (booking.insuranceFee > 0) ...[
            const SizedBox(height: 8),
            _Row(
              label: 'Asuransi perjalanan',
              value: formatRupiah(booking.insuranceFee),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(),
          ),
          _Row(
            label: 'Total pembayaran',
            value: formatRupiah(booking.total),
            bold: true,
          ),
          const SizedBox(height: 8),
          _Row(label: 'Metode pembayaran', value: booking.paymentMethod.label),
          const SizedBox(height: 8),
          _Row(
            label: 'Status pembayaran',
            value: paymentStatusLabel(booking.paid),
            valueColor: booking.paid ? AppColors.primaryDark : AppColors.amber,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 12.5 : 11.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              color: bold ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 11.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final cancelled = booking.status == BookingStatus.cancelled;
    final confirmed =
        booking.status == BookingStatus.active ||
        booking.status == BookingStatus.completed;
    final completed = booking.status == BookingStatus.completed;

    final steps = <(String, String, bool, bool)>[
      ('Pesanan dibuat', formatSchedule(booking.createdAt), true, false),
      (
        'Pembayaran',
        booking.paid ? 'Pembayaran berhasil' : 'Menunggu pembayaran',
        booking.paid,
        false,
      ),
      (
        cancelled ? 'Pesanan dibatalkan' : 'Konfirmasi pesanan',
        cancelled
            ? 'Pesanan tidak dilanjutkan'
            : (confirmed
                  ? 'Pesanan dikonfirmasi oleh BikeRent'
                  : 'Menunggu konfirmasi tim BikeRent'),
        cancelled ? true : confirmed,
        cancelled,
      ),
      (
        'Selesai',
        completed ? 'Sepeda sudah dikembalikan' : 'Belum selesai',
        completed,
        false,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Pesanan',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < steps.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: steps[i].$4
                            ? AppColors.danger
                            : (steps[i].$3
                                  ? AppColors.primary
                                  : AppColors.surfaceAlt),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        steps[i].$4
                            ? Icons.close_rounded
                            : (steps[i].$3
                                  ? Icons.check_rounded
                                  : Icons.circle_outlined),
                        size: 13,
                        color: steps[i].$3 || steps[i].$4
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                    if (i != steps.length - 1)
                      Container(
                        width: 2,
                        height: 34,
                        color: steps[i].$3
                            ? AppColors.primarySoft
                            : AppColors.border,
                      ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].$1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          steps[i].$2,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
