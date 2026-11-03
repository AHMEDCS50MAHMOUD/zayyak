import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zayyak/features/cart/data/models/cart_item_model.dart';
import 'package:zayyak/features/cart/domain/entities/cart_item.dart';

abstract interface class CartLocalDataSource {
  Future<List<CartItemModel>> load(String userId);

  Future<void> save(String userId, List<CartItem> items);
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  const CartLocalDataSourceImpl();

  String _key(String userId) => 'cart_$userId';

  @override
  Future<List<CartItemModel>> load(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(userId));
    if (raw == null) return const [];
    final list = jsonDecode(raw) as List<dynamic>;
    return [
      for (final e in list)
        CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  @override
  Future<void> save(String userId, List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    if (items.isEmpty) {
      await prefs.remove(_key(userId));
      return;
    }
    await prefs.setString(
      _key(userId),
      jsonEncode(items.map(CartItemModel.toJson).toList()),
    );
  }
}
