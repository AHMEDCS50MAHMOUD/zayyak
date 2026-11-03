import 'package:equatable/equatable.dart';

/// Filters for browsing products as a customer.
class CatalogQuery extends Equatable {
  const CatalogQuery({
    this.categoryId,
    this.search,
    this.storeId,
    this.limit = 60,
  });

  final String? categoryId;
  final String? search;
  final String? storeId;
  final int limit;

  @override
  List<Object?> get props => [categoryId, search, storeId, limit];
}
