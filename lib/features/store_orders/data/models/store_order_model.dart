import 'package:zayyak/features/orders/domain/entities/order_line.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';
import 'package:zayyak/features/payments/domain/entities/payment_status.dart';
import 'package:zayyak/features/store_orders/domain/entities/store_order.dart';

class StoreOrderModel extends StoreOrder {
  const StoreOrderModel({
    required super.id,
    required super.status,
    required super.subtotal,
    required super.discount,
    required super.shippingFee,
    required super.total,
    required super.commissionAmount,
    required super.createdAt,
    required super.customerName,
    required super.customerPhone,
    required super.address,
    required super.city,
    required super.lines,
    super.notes,
    super.paymentMethod,
    super.paymentStatus,
    super.deliveryLat,
    super.deliveryLng,
  });

  /// Expects an `orders` row with embedded `order_items(*)`.
  factory StoreOrderModel.fromJson(Map<String, dynamic> json) {
    final rawLines = (json['order_items'] as List?) ?? const [];

    return StoreOrderModel(
      id: json['id'] as String,
      status: OrderStatus.fromString(json['status'] as String),
      subtotal: (json['subtotal'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      shippingFee: (json['shipping_fee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      commissionAmount: (json['commission_amount'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      customerName: json['shipping_name'] as String,
      customerPhone: json['shipping_phone'] as String,
      address: json['shipping_address'] as String,
      city: json['shipping_city'] as String,
      notes: json['notes'] as String?,
      paymentMethod:
          PaymentMethod.fromString(json['payment_method'] as String? ?? 'cash'),
      paymentStatus: PaymentStatus.fromString(
        json['payment_status'] as String? ?? 'pending',
      ),
      deliveryLat: (json['delivery_lat'] as num?)?.toDouble(),
      deliveryLng: (json['delivery_lng'] as num?)?.toDouble(),
      lines: [
        for (final l in rawLines)
          OrderLine(
            productName: (l as Map)['product_name'] as String,
            size: l['size'] as String,
            color: l['color'] as String,
            unitPrice: (l['unit_price'] as num).toDouble(),
            quantity: (l['quantity'] as num).toInt(),
          ),
      ],
    );
  }
}
