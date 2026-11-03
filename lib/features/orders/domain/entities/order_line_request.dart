import 'package:equatable/equatable.dart';

/// What the customer asks to buy: only the variant and the quantity.
/// Prices are never sent - the server reads them from the database.
class OrderLineRequest extends Equatable {
  const OrderLineRequest({required this.variantId, required this.quantity});

  final String variantId;
  final int quantity;

  @override
  List<Object?> get props => [variantId, quantity];
}
