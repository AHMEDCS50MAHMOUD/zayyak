import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/orders/domain/entities/order_line_request.dart';
import 'package:zayyak/features/orders/domain/repositories/order_placer.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';

class PlaceOrder implements UseCase<String, PlaceOrderParams> {
  const PlaceOrder(this._placer);
  final OrderPlacer _placer;

  @override
  Future<Either<Failure, String>> call(PlaceOrderParams params) {
    final notes = params.notes?.trim();
    return _placer.placeOrder(
      items: params.items,
      couponCodes: params.couponCodes,
      name: params.name.trim(),
      phone: params.phone.trim(),
      address: params.address.trim(),
      city: params.city.trim(),
      notes: (notes == null || notes.isEmpty) ? null : notes,
      paymentMethod: params.paymentMethod,
      addressId: params.addressId,
    );
  }
}

class PlaceOrderParams extends Equatable {
  const PlaceOrderParams({
    required this.items,
    required this.couponCodes,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    this.notes,
    this.paymentMethod = PaymentMethod.cash,
    this.addressId,
  });

  final List<OrderLineRequest> items;
  final List<String> couponCodes;
  final String name;
  final String phone;
  final String address;
  final String city;
  final String? notes;

  /// How the customer will pay (cash on delivery by default).
  final PaymentMethod paymentMethod;

  /// A saved address: the server then takes the delivery details, the GPS
  /// point and the address snapshot from it.
  final String? addressId;

  @override
  List<Object?> get props => [
        items,
        couponCodes,
        name,
        phone,
        address,
        city,
        notes,
        paymentMethod,
        addressId,
      ];
}
