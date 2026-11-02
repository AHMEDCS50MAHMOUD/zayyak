import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/products/data/datasources/product_image_remote_datasource.dart';
import 'package:zayyak/features/products/data/datasources/product_remote_datasource.dart';
import 'package:zayyak/features/products/data/repositories/product_image_repository_impl.dart';
import 'package:zayyak/features/products/data/repositories/product_repository_impl.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/domain/entities/product_category.dart';
import 'package:zayyak/features/products/domain/repositories/product_image_uploader.dart';
import 'package:zayyak/features/products/domain/repositories/product_reader.dart';
import 'package:zayyak/features/products/domain/repositories/product_writer.dart';
import 'package:zayyak/features/products/domain/usecases/delete_product.dart';
import 'package:zayyak/features/products/domain/usecases/get_categories.dart';
import 'package:zayyak/features/products/domain/usecases/get_store_products.dart';
import 'package:zayyak/features/products/domain/usecases/save_product.dart';
import 'package:zayyak/features/products/domain/usecases/set_product_active.dart';
import 'package:zayyak/features/products/domain/usecases/upload_product_image.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

final _productRepositoryProvider = Provider<ProductRepositoryImpl>(
  (ref) => ProductRepositoryImpl(
    ProductRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

// One implementation, exposed through narrow interfaces (ISP).
final productReaderProvider = Provider<ProductReader>(
  (ref) => ref.watch(_productRepositoryProvider),
);

final productWriterProvider = Provider<ProductWriter>(
  (ref) => ref.watch(_productRepositoryProvider),
);

final productImageUploaderProvider = Provider<ProductImageUploader>(
  (ref) => ProductImageRepositoryImpl(
    ProductImageRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final getStoreProductsUseCaseProvider = Provider<GetStoreProducts>(
  (ref) => GetStoreProducts(ref.watch(productReaderProvider)),
);

final getCategoriesUseCaseProvider = Provider<GetCategories>(
  (ref) => GetCategories(ref.watch(productReaderProvider)),
);

final saveProductUseCaseProvider = Provider<SaveProduct>(
  (ref) => SaveProduct(ref.watch(productWriterProvider)),
);

final deleteProductUseCaseProvider = Provider<DeleteProduct>(
  (ref) => DeleteProduct(ref.watch(productWriterProvider)),
);

final setProductActiveUseCaseProvider = Provider<SetProductActive>(
  (ref) => SetProductActive(ref.watch(productWriterProvider)),
);

final uploadProductImageUseCaseProvider = Provider<UploadProductImage>(
  (ref) => UploadProductImage(ref.watch(productImageUploaderProvider)),
);

/// Products of the signed-in owner's store.
final storeProductsProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) async {
    final store = ref.watch(myStoreProvider).value;
    if (store == null) return const [];
    final result = await ref.watch(getStoreProductsUseCaseProvider)(store.id);
    return result.getOrThrow();
  },
);

final categoriesProvider = FutureProvider.autoDispose<List<ProductCategory>>(
  (ref) async {
    final result =
        await ref.watch(getCategoriesUseCaseProvider)(const NoParams());
    return result.getOrThrow();
  },
);
