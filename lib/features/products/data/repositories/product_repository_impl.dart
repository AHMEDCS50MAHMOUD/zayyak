import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/products/data/datasources/product_remote_datasource.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/domain/entities/product_category.dart';
import 'package:zayyak/features/products/domain/entities/product_draft.dart';
import 'package:zayyak/features/products/domain/repositories/product_reader.dart';
import 'package:zayyak/features/products/domain/repositories/product_writer.dart';

class ProductRepositoryImpl implements ProductReader, ProductWriter {
  const ProductRepositoryImpl(this._remote);
  final ProductRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Product>>> getStoreProducts(String storeId) =>
      guardCall<List<Product>>(() => _remote.getStoreProducts(storeId));

  @override
  Future<Either<Failure, List<ProductCategory>>> getCategories() =>
      guardCall<List<ProductCategory>>(_remote.getCategories);

  @override
  Future<Either<Failure, String>> saveProduct(ProductDraft draft) =>
      guardCall(() => _remote.saveProduct(draft));

  @override
  Future<Either<Failure, Unit>> deleteProduct(String productId) =>
      guardCall(() async {
        await _remote.deleteProduct(productId);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setProductActive({
    required String productId,
    required bool isActive,
  }) =>
      guardCall(() async {
        await _remote.setProductActive(
          productId: productId,
          isActive: isActive,
        );
        return unit;
      });
}
