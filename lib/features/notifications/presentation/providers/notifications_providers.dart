import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:zayyak/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:zayyak/features/notifications/domain/entities/notification.dart';
import 'package:zayyak/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:zayyak/features/notifications/domain/usecases/get_notifications.dart';
import 'package:zayyak/features/notifications/domain/usecases/mark_all_read.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) {
    final uid = ref.watch(authControllerProvider).value?.id;
    return NotificationsRepositoryImpl(
      NotificationsRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
      uid,
    );
  },
);

final getNotificationsUseCaseProvider = Provider<GetNotifications>(
  (ref) => GetNotifications(ref.watch(notificationsRepositoryProvider)),
);

final markAllReadUseCaseProvider = Provider<MarkAllRead>(
  (ref) => MarkAllRead(ref.watch(notificationsRepositoryProvider)),
);

/// All notifications for the current user.
final notificationsProvider =
    FutureProvider.autoDispose<List<AppNotification>>((ref) async {
  final result =
      await ref.watch(getNotificationsUseCaseProvider)(const NoParams());
  return result.getOrThrow();
});

/// Unread count badge.
final unreadCountProvider = Provider.autoDispose<int>((ref) {
  final notifs = ref.watch(notificationsProvider).value ?? const [];
  return notifs.where((n) => !n.isRead).length;
});

/// Realtime stream — listened to in AppShell to show toasts.
final newNotificationStreamProvider =
    StreamProvider.autoDispose<AppNotification>((ref) {
  return ref.watch(notificationsRepositoryProvider).watchNewNotifications();
});
