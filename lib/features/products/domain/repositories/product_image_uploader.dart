import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';

abstract interface class ProductImageUploader {
  /// Uploads an image and returns its public URL.
  Future<Either<Failure, String>> uploadProductImage({
    required String storeId,
    required Uint8List bytes,
    required String fileName,
  });
}
