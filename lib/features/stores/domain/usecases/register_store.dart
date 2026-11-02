import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/stores/domain/repositories/store_repository.dart';

class RegisterStore implements UseCase<Unit, RegisterStoreParams> {
  const RegisterStore(this._repository);
  final StoreRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(RegisterStoreParams params) {
    return _repository.registerStore(
      name: params.name.trim(),
      slug: _generateSlug(),
      city: params.city.trim(),
      phone: params.phone.trim(),
      whatsappNumber: _blankToNull(params.whatsappNumber),
      description: _blankToNull(params.description),
    );
  }

  // Store names are Arabic, so the unique slug is generated, not derived.
  String _generateSlug() =>
      'store-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

  String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

class RegisterStoreParams extends Equatable {
  const RegisterStoreParams({
    required this.name,
    required this.city,
    required this.phone,
    this.whatsappNumber,
    this.description,
  });

  final String name;
  final String city;
  final String phone;
  final String? whatsappNumber;
  final String? description;

  @override
  List<Object?> get props => [name, city, phone, whatsappNumber, description];
}
