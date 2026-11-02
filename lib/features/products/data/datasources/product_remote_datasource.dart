import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/products/data/models/product_category_model.dart';
import 'package:zayyak/features/products/data/models/product_model.dart';
import 'package:zayyak/features/products/data/models/product_variant_model.dart';
import 'package:zayyak/features/products/domain/entities/product_draft.dart';

abstract interface class ProductRemoteDataSource {
  Future<List<ProductModel>> getStoreProducts(String storeId);

  Future<List<ProductCategoryModel>> getCategories();

  Future<String> saveProduct(ProductDraft draft);

  Future<void> deleteProduct(String productId);

  Future<void> setProductActive({
    required String productId,
    required bool isActive,
  });
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<List<ProductModel>> getStoreProducts(String storeId) async {
    final rows = await _client
        .from('products')
        .select('*, product_variants(*)')
        .eq('store_id', storeId)
        .order('created_at', ascending: false);
    return rows.map(ProductModel.fromJson).toList();
  }

  @override
  Future<List<ProductCategoryModel>> getCategories() async {
    final rows = await _client.from('categories').select().order('sort_order');
    return rows.map(ProductCategoryModel.fromJson).toList();
  }

  @override
  Future<String> saveProduct(ProductDraft draft) async {
    final id = await _client.rpc<dynamic>(
      'save_product',
      params: {
        'p_product_id': draft.id,
        'p_store': draft.storeId,
        'p_category': draft.categoryId,
        'p_name': draft.name,
        'p_description': draft.description,
        'p_base_price': draft.basePrice,
        'p_is_active': draft.isActive,
        'p_color_images': draft.colorImages,
        'p_variants': draft.variants.map(ProductVariantModel.toRpcJson).toList(),
      },
    );
    return id as String;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _client.from('products').delete().eq('id', productId);
  }

  @override
  Future<void> setProductActive({
    required String productId,
    required bool isActive,
  }) async {
    await _client
        .from('products')
        .update({'is_active': isActive}).eq('id', productId);
  }
}
