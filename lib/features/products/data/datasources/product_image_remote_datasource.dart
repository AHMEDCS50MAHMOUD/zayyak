import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class ProductImageRemoteDataSource {
  Future<String> uploadProductImage({
    required String storeId,
    required Uint8List bytes,
    required String fileName,
  });
}

class ProductImageRemoteDataSourceImpl implements ProductImageRemoteDataSource {
  const ProductImageRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  static const _bucket = 'product-images';

  @override
  Future<String> uploadProductImage({
    required String storeId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final extension = _extensionOf(fileName);
    // Generated ASCII name: Arabic file names are rejected by storage.
    final path = '$storeId/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await _client.storage.from(_bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: _mimeOf(extension)),
        );
    return _client.storage.from(_bucket).getPublicUrl(path);
  }

  String _extensionOf(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final ext = dot == -1 ? '' : fileName.substring(dot + 1).toLowerCase();
    return const {'jpg', 'jpeg', 'png', 'webp'}.contains(ext) ? ext : 'jpg';
  }

  String _mimeOf(String extension) => switch (extension) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };
}
