import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:zayyak/features/notifications/domain/entities/notification.dart';
import 'package:zayyak/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._remote, this._userId);
  final NotificationsRemoteDataSource _remote;
  final String? _userId;

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() =>
      guardCall<List<AppNotification>>(_remote.getNotifications);

  @override
  Future<Either<Failure, Unit>> markRead(String notificationId) =>
      guardCall(() async {
        await _remote.markRead(notificationId);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> markAllRead() =>
      guardCall(() async {
        await _remote.markAllRead();
        return unit;
      });

  @override
  Stream<AppNotification> watchNewNotifications() {
    final uid = _userId;
    if (uid == null) return const Stream.empty();
    return _remote.watchNewNotifications(uid);
  }
}
