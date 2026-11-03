import 'package:zayyak/features/stores/domain/entities/store.dart';

class StoreModel extends Store {
  const StoreModel({
    required super.id,
    required super.ownerId,
    required super.name,
    required super.slug,
    required super.city,
    required super.phone,
    required super.status,
    super.whatsappNumber,
    super.description,
    super.shippingFee,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      city: json['city'] as String,
      phone: json['phone'] as String,
      whatsappNumber: json['whatsapp_number'] as String?,
      description: json['description'] as String?,
      shippingFee: (json['shipping_fee'] as num?)?.toDouble() ?? 0,
      status: StoreStatus.fromString(json['status'] as String),
    );
  }
}
