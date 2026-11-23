import 'package:zayyak/features/addresses/domain/entities/address_draft.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';

class CustomerAddressModel extends CustomerAddress {
  const CustomerAddressModel({
    required super.id,
    required super.customerId,
    required super.label,
    required super.fullName,
    required super.phone,
    required super.city,
    required super.street,
    required super.isDefault,
    required super.createdAt,
    super.area,
    super.building,
    super.floor,
    super.apartment,
    super.notes,
    super.lat,
    super.lng,
  });

  factory CustomerAddressModel.fromJson(Map<String, dynamic> json) {
    return CustomerAddressModel(
      id:         json['id'] as String,
      customerId: json['customer_id'] as String,
      label:      json['label'] as String? ?? 'المنزل',
      fullName:   json['full_name'] as String,
      phone:      json['phone'] as String,
      city:       json['city'] as String,
      area:       json['area'] as String?,
      street:     json['street'] as String,
      building:   json['building'] as String?,
      floor:      json['floor'] as String?,
      apartment:  json['apartment'] as String?,
      notes:      json['notes'] as String?,
      lat:        (json['lat'] as num?)?.toDouble(),
      lng:        (json['lng'] as num?)?.toDouble(),
      isDefault:  json['is_default'] as bool,
      createdAt:  DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }

  static Map<String, dynamic> draftToJson(
    AddressDraft draft,
    String customerId,
  ) =>
      {
        'customer_id': customerId,
        'label':       draft.label,
        'full_name':   draft.fullName,
        'phone':       draft.phone,
        'city':        draft.city,
        'area':        draft.area,
        'street':      draft.street,
        'building':    draft.building,
        'floor':       draft.floor,
        'apartment':   draft.apartment,
        'notes':       draft.notes,
        'lat':         draft.lat,
        'lng':         draft.lng,
        'is_default':  draft.isDefault,
      };
}
