import 'package:material_ui/material_ui.dart';

enum NotificationType { promo, order, info }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.type,
    this.read = false,
  });

  final String id;
  final String title;
  final String message;
  final String timeLabel;
  final NotificationType type;
  final bool read;

  IconData get icon {
    switch (type) {
      case NotificationType.promo:
        return Icons.local_offer_rounded;
      case NotificationType.order:
        return Icons.receipt_long_rounded;
      case NotificationType.info:
        return Icons.info_rounded;
    }
  }

  AppNotification markRead() {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      timeLabel: timeLabel,
      type: type,
      read: true,
    );
  }
}
