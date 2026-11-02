import 'package:equatable/equatable.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

/// A store as seen by the platform admin (with its owner's contact info).
class AdminStore extends Equatable {
  const AdminStore({
    required this.store,
    required this.ownerName,
    this.ownerPhone,
  });

  final Store store;
  final String ownerName;
  final String? ownerPhone;

  @override
  List<Object?> get props => [store, ownerName, ownerPhone];
}
