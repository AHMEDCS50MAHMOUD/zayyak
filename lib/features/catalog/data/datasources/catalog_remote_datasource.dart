import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/products/data/models/product_model.dart';
import 'package:zayyak/features/stores/data/models/store_model.dart';

abstract interface class CatalogRemoteDataSource {
  Future<List<ProductModel>> getProducts(CatalogQuery query);

  Future<List<StoreModel>> getStores();
}

/// Row Level Security already hides inactive products and stores that
/// cannot sell, so no extra filtering is needed here.
class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  const CatalogRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<List<ProductModel>> getProducts(CatalogQuery query) async {
    var request = _client
        .from('products')
        .select('*, product_variants(*), stores(name)')
        .eq('is_active', true);

    final storeId = query.storeId;
    if (storeId != null) request = request.eq('store_id', storeId);

    final categoryId = query.categoryId;
    if (categoryId != null) request = request.eq('category_id', categoryId);

    final search = query.search?.trim();
    if (search != null && search.isNotEmpty) {
      request = request.ilike('name', '%$search%');
    }

    final rows = await request
        .order('created_at', ascending: false)
        .limit(query.limit);
    return rows.map(ProductModel.fromJson).toList();
  }

  @override
  Future<List<StoreModel>> getStores() async {
    final rows = await _client
        .from('stores')
        .select()
        .eq('status', 'active')
        .order('name');
    return rows.map(StoreModel.fromJson).toList();
  }
}
