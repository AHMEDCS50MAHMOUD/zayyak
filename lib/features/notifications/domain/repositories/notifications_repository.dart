import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/notifications/domain/entities/notification.dart';

abstract interface class NotificationsRepository {
  /// Returns the current user's notifications, newest first.
  Future<Either<Failure, List<AppNotification>>> getNotifications();

  /// Mark one notification as read.
  Future<Either<Failure, Unit>> markRead(String notificationId);

  /// Mark all as read.
  Future<Either<Failure, Unit>> markAllRead();

  /// Realtime stream of new notifications for the current user.
  Stream<AppNotification> watchNewNotifications();
}
