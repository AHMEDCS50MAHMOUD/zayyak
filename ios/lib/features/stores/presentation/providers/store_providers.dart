import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/features/stores/data/datasources/store_remote_datasource.dart';
import 'package:zayyak/features/stores/data/repositories/store_repository_impl.dart';
import 'package:zayyak/features/stores/domain/repositories/store_repository.dart';
import 'package:zayyak/features/stores/domain/usecases/get_my_store.dart';
import 'package:zayyak/features/stores/domain/usecases/register_store.dart';

final storeRepositoryProvider = Provider<StoreRepository>(
  (ref) => StoreRepositoryImpl(
    StoreRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final getMyStoreUseCaseProvider = Provider<GetMyStore>(
  (ref) => GetMyStore(ref.watch(storeRepositoryProvider)),
);

final registerStoreUseCaseProvider = Provider<RegisterStore>(
  (ref) => RegisterStore(ref.watch(storeRepositoryProvider)),
);
