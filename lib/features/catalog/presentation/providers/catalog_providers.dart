import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:zayyak/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/catalog/domain/repositories/catalog_reader.dart';
import 'package:zayyak/features/catalog/domain/usecases/get_catalog_products.dart';
import 'package:zayyak/features/catalog/domain/usecases/get_catalog_stores.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

final catalogReaderProvider = Provider<CatalogReader>(
  (ref) => CatalogRepositoryImpl(
    CatalogRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final getCatalogProductsUseCaseProvider = Provider<GetCatalogProducts>(
  (ref) => GetCatalogProducts(ref.watch(catalogReaderProvider)),
);

final getCatalogStoresUseCaseProvider = Provider<GetCatalogStores>(
  (ref) => GetCatalogStores(ref.watch(catalogReaderProvider)),
);

final catalogProductsProvider =
    FutureProvider.autoDispose.family<List<Product>, CatalogQuery>(
  (ref, query) async {
    final result = await ref.watch(getCatalogProductsUseCaseProvider)(query);
    return result.getOrThrow();
  },
);

final catalogStoresProvider = FutureProvider.autoDispose<List<Store>>(
  (ref) async {
    final result =
        await ref.watch(getCatalogStoresUseCaseProvider)(const NoParams());
    return result.getOrThrow();
  },
);
