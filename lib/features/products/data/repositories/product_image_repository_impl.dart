import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/products/data/datasources/product_image_remote_datasource.dart';
import 'package:zayyak/features/products/domain/repositories/product_image_uploader.dart';

class ProductImageRepositoryImpl implements ProductImageUploader {
  const ProductImageRepositoryImpl(this._remote);
  final ProductImageRemoteDataSource _remote;

  @override
  Future<Either<Failure, String>> uploadProductImage({
    required String storeId,
    required Uint8List bytes,
    required String fileName,
  }) =>
      guardCall(
        () => _remote.uploadProductImage(
          storeId: storeId,
          bytes: bytes,
          fileName: fileName,
        ),
      );
}
