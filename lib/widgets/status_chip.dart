import 'package:material_ui/material_ui.dart';

import '../models/booking.dart';
import '../theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.compact = false});

  final BookingStatus status;
  final bool compact;

  Color get _color {
    switch (status) {
      case BookingStatus.waitingConfirmation:
        return AppColors.amber;
      case BookingStatus.active:
        return AppColors.primaryDark;
      case BookingStatus.completed:
        return AppColors.info;
      case BookingStatus.cancelled:
        return AppColors.danger;
    }
  }

  IconData get _icon {
    switch (status) {
      case BookingStatus.waitingConfirmation:
        return Icons.hourglass_top_rounded;
      case BookingStatus.active:
        return Icons.play_circle_fill_rounded;
      case BookingStatus.completed:
        return Icons.check_circle_rounded;
      case BookingStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: compact ? 12 : 14, color: _color),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: _color,
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentStatusChip extends StatelessWidget {
  const PaymentStatusChip({super.key, required this.paid});

  final bool paid;

  @override
  Widget build(BuildContext context) {
    final color = paid ? AppColors.primaryDark : AppColors.amber;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          paid ? Icons.verified_rounded : Icons.schedule_rounded,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 5),
        Text(
          paid ? 'Sudah Dibayar' : 'Belum Dibayar',
          style: TextStyle(
            color: color,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
