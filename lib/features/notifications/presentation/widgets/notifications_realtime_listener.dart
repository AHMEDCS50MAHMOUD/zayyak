import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/features/notifications/domain/entities/notification.dart';
import 'package:zayyak/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:zayyak/features/notifications/presentation/widgets/notification_toast.dart';

class NotificationsRealtimeListener extends ConsumerWidget {
  const NotificationsRealtimeListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<AppNotification>>(newNotificationStreamProvider, (
      _,
      next,
    ) {
      next.whenData((notification) {
        if (!notification.isRead) {
          showNotificationToast(context, notification);
          ref.invalidate(notificationsProvider);
        }
      });
    });

    return child;
  }
}
