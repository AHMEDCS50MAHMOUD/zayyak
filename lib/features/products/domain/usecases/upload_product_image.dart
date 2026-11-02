import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/products/domain/repositories/product_image_uploader.dart';

class UploadProductImage
    implements UseCase<String, UploadProductImageParams> {
  const UploadProductImage(this._uploader);
  final ProductImageUploader _uploader;

  @override
  Future<Either<Failure, String>> call(UploadProductImageParams params) =>
      _uploader.uploadProductImage(
        storeId: params.storeId,
        bytes: params.bytes,
        fileName: params.fileName,
      );
}

class UploadProductImageParams extends Equatable {
  const UploadProductImageParams({
    required this.storeId,
    required this.bytes,
    required this.fileName,
  });

  final String storeId;
  final Uint8List bytes;
  final String fileName;

  @override
  List<Object?> get props => [storeId, fileName, bytes];
}
