import 'package:equatable/equatable.dart';

enum NotificationType {
  // Customer
  orderConfirmed,
  orderShipped,
  orderDelivered,
  orderCancelled,
  paymentReceived,
  // Store owner
  newOrder,
  orderCancelledByCustomer,
  subscriptionExpiring,
  subscriptionRenewed,
  subscriptionExpired,
  // Admin
  newStoreRegistration,
  storeApprovalNeeded;

  static NotificationType fromString(String v) => switch (v) {
        'order_confirmed'            => NotificationType.orderConfirmed,
        'order_shipped'              => NotificationType.orderShipped,
        'order_delivered'            => NotificationType.orderDelivered,
        'order_cancelled'            => NotificationType.orderCancelled,
        'payment_received'           => NotificationType.paymentReceived,
        'new_order'                  => NotificationType.newOrder,
        'order_cancelled_by_customer'=> NotificationType.orderCancelledByCustomer,
        'subscription_expiring'      => NotificationType.subscriptionExpiring,
        'subscription_renewed'       => NotificationType.subscriptionRenewed,
        'subscription_expired'       => NotificationType.subscriptionExpired,
        'new_store_registration'     => NotificationType.newStoreRegistration,
        'store_approval_needed'      => NotificationType.storeApprovalNeeded,
        _                            => NotificationType.orderConfirmed,
      };

  String get icon => switch (this) {
        NotificationType.newOrder                  => '🛍️',
        NotificationType.orderConfirmed            => '✅',
        NotificationType.orderShipped              => '🚚',
        NotificationType.orderDelivered            => '🎉',
        NotificationType.orderCancelled ||
        NotificationType.orderCancelledByCustomer  => '❌',
        NotificationType.paymentReceived           => '💰',
        NotificationType.subscriptionExpiring      => '⚠️',
        NotificationType.subscriptionRenewed       => '✅',
        NotificationType.subscriptionExpired       => '🔴',
        NotificationType.newStoreRegistration ||
        NotificationType.storeApprovalNeeded       => '🏪',
      };
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    this.relatedId,
    this.relatedType,
  });

  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;
  final String? relatedId;
  final String? relatedType;

  @override
  List<Object?> get props =>
      [id, userId, type, title, body, isRead, createdAt, relatedId];
}
