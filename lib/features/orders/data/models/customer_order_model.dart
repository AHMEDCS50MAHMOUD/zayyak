import 'package:zayyak/features/orders/domain/entities/customer_order.dart';
import 'package:zayyak/features/orders/domain/entities/order_line.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';
import 'package:zayyak/features/payments/domain/entities/payment_status.dart';

class CustomerOrderModel extends CustomerOrder {
  const CustomerOrderModel({
    required super.id,
    required super.checkoutId,
    required super.storeName,
    required super.status,
    required super.subtotal,
    required super.discount,
    required super.shippingFee,
    required super.total,
    required super.createdAt,
    required super.lines,
    super.paymentMethod,
    super.paymentStatus,
  });

  /// Expects an `orders` row with embedded `stores(name)` and `order_items(*)`.
  factory CustomerOrderModel.fromJson(Map<String, dynamic> json) {
    final store = json['stores'];
    final rawLines = (json['order_items'] as List?) ?? const [];

    return CustomerOrderModel(
      id: json['id'] as String,
      checkoutId: json['checkout_id'] as String,
      storeName: (store is Map ? store['name'] as String? : null) ?? 'متجر',
      status: OrderStatus.fromString(json['status'] as String),
      subtotal: (json['subtotal'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      shippingFee: (json['shipping_fee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      paymentMethod:
          PaymentMethod.fromString(json['payment_method'] as String? ?? 'cash'),
      paymentStatus: PaymentStatus.fromString(
        json['payment_status'] as String? ?? 'pending',
      ),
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
