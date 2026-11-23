import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/addresses/data/datasources/addresses_remote_datasource.dart';
import 'package:zayyak/features/addresses/data/repositories/addresses_repository_impl.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
import 'package:zayyak/features/addresses/domain/repositories/addresses_repository.dart';
import 'package:zayyak/features/addresses/domain/usecases/get_my_addresses.dart';
import 'package:zayyak/features/addresses/domain/usecases/save_address.dart';

final addressesRepositoryProvider = Provider<AddressesRepository>(
  (ref) {
    final client = ref.watch(supabaseClientProvider);
    return AddressesRepositoryImpl(
      AddressesRemoteDataSourceImpl(client),
      client,
    );
  },
);

final getMyAddressesUseCaseProvider = Provider<GetMyAddresses>(
  (ref) => GetMyAddresses(ref.watch(addressesRepositoryProvider)),
);

final saveAddressUseCaseProvider = Provider<SaveAddress>(
  (ref) => SaveAddress(ref.watch(addressesRepositoryProvider)),
);

final myAddressesProvider =
    FutureProvider.autoDispose<List<CustomerAddress>>((ref) async {
  final result =
      await ref.watch(getMyAddressesUseCaseProvider)(const NoParams());
  return result.getOrThrow();
});

final defaultAddressProvider =
    Provider.autoDispose<CustomerAddress?>((ref) {
  final addresses = ref.watch(myAddressesProvider).value ?? const [];
  try {
    return addresses.firstWhere((a) => a.isDefault);
  } catch (_) {
    return addresses.isEmpty ? null : addresses.first;
  }
});
