import 'package:equatable/equatable.dart';

/// What the user submits when creating or editing an address.
class AddressDraft extends Equatable {
  const AddressDraft({
    required this.label,
    required this.fullName,
    required this.phone,
    required this.city,
    required this.street,
    required this.isDefault,
    this.id,
    this.area,
    this.building,
    this.floor,
    this.apartment,
    this.notes,
    this.lat,
    this.lng,
  });

  /// null = new address
  final String? id;
  final String label;
  final String fullName;
  final String phone;
  final String city;
  final String? area;
  final String street;
  final String? building;
  final String? floor;
  final String? apartment;
  final String? notes;
  final double? lat;
  final double? lng;
  final bool isDefault;

  @override
  List<Object?> get props => [
        id, label, fullName, phone, city, area, street,
        building, floor, apartment, notes, lat, lng, isDefault,
      ];
}
