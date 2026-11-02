import 'package:zayyak/features/admin/domain/entities/admin_store.dart';
import 'package:zayyak/features/stores/data/models/store_model.dart';

class AdminStoreModel extends AdminStore {
  const AdminStoreModel({
    required super.store,
    required super.ownerName,
    super.ownerPhone,
  });

  /// Expects a `stores` row with an embedded `profiles(full_name, phone)`.
  factory AdminStoreModel.fromJson(Map<String, dynamic> json) {
    final raw = json['profiles'];
    final Map<String, dynamic>? owner = raw is List
        ? (raw.isEmpty ? null : raw.first as Map<String, dynamic>)
        : raw as Map<String, dynamic>?;

    return AdminStoreModel(
      store: StoreModel.fromJson(json),
      ownerName: (owner?['full_name'] as String?) ?? '',
      ownerPhone: owner?['phone'] as String?,
    );
  }
}
