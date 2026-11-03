import 'package:equatable/equatable.dart';

enum StoreStatus {
  pending,
  active,
  suspended,
  rejected;

  static StoreStatus fromString(String value) => StoreStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => StoreStatus.pending,
      );
}

class Store extends Equatable {
  const Store({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.slug,
    required this.city,
    required this.phone,
    required this.status,
    this.whatsappNumber,
    this.description,
    this.shippingFee = 0,
  });

  final String id;
  final String ownerId;
  final String name;
  final String slug;
  final String city;
  final String phone;
  final String? whatsappNumber;
  final String? description;
  final double shippingFee;
  final StoreStatus status;

  bool get isActive => status == StoreStatus.active;

  @override
  List<Object?> get props => [
        id,
        ownerId,
        name,
        slug,
        city,
        phone,
        whatsappNumber,
        description,
        shippingFee,
        status,
      ];
}
