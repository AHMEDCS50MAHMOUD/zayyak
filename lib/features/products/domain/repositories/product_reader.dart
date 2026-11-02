import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/domain/entities/product_category.dart';

abstract interface class ProductReader {
  Future<Either<Failure, List<Product>>> getStoreProducts(String storeId);

  Future<Either<Failure, List<ProductCategory>>> getCategories();
}
