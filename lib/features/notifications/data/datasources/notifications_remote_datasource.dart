import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/notifications/data/models/notification_model.dart';

abstract interface class NotificationsRemoteDataSource {
  Future<List<NotificationModel>> getNotifications();

  Future<void> markRead(String notificationId);

  Future<void> markAllRead();

  Stream<NotificationModel> watchNewNotifications(String userId);
}

class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  const NotificationsRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<List<NotificationModel>> getNotifications() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return const [];
    final rows = await _client
        .from('notifications')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(100);
    return rows.map(NotificationModel.fromJson).toList();
  }

  @override
  Future<void> markRead(String notificationId) async {
    await _client
        .from('notifications')
        .update({'is_read': true}).eq('id', notificationId);
  }

  @override
  Future<void> markAllRead() async {
    await _client.rpc<dynamic>('mark_all_notifications_read');
  }

  @override
  Stream<NotificationModel> watchNewNotifications(String userId) {
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(1)
        .map((rows) {
          if (rows.isEmpty) return null;
          return NotificationModel.fromJson(rows.first);
        })
        .where((n) => n != null)
        .cast<NotificationModel>();
  }
}
