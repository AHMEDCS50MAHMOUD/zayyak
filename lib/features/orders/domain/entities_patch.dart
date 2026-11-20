// ─────────────────────────────────────────────────────────────────────────────
// PATCH — add payment fields to CustomerOrder and StoreOrder
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. In customer_order.dart, add these fields to the class:
//    final PaymentMethod paymentMethod;
//    final PaymentStatus paymentStatus;
//
//    And update fromJson in CustomerOrderModel:
//    paymentMethod: PaymentMethod.fromString(
//        json['payment_method'] as String? ?? 'cash'),
//    paymentStatus: PaymentStatus.fromString(
//        json['payment_status'] as String? ?? 'pending'),
//
// 2. Same additions in store_order.dart & StoreOrderModel.fromJson
//
// 3. Import in both files:
//    import 'package:zayyak/features/payments/domain/entities/payment_method.dart';
//    import 'package:zayyak/features/payments/domain/entities/payment_status.dart';
// ─────────────────────────────────────────────────────────────────────────────
