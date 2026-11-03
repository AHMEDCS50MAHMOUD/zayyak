import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:zayyak/features/cart/domain/entities/cart_item.dart';

/// Immutable cart. All cart rules live here (no Flutter, no storage).
class Cart extends Equatable {
  const Cart([this.items = const []]);

  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal => items.fold(0, (sum, i) => sum + i.lineTotal);

  /// Items grouped by store: each group becomes one order at checkout.
  Map<String, List<CartItem>> get byStore {
    final groups = <String, List<CartItem>>{};
    for (final item in items) {
      groups.putIfAbsent(item.storeId, () => []).add(item);
    }
    return groups;
  }

  Cart add(CartItem item) {
    final index = items.indexWhere((i) => i.variantId == item.variantId);
    if (index == -1) {
      return Cart([
        ...items,
        item.copyWith(quantity: _bounded(item.quantity, item.maxQuantity)),
      ]);
    }
    final existing = items[index];
    final merged = _bounded(existing.quantity + item.quantity, item.maxQuantity);
    return Cart([
      for (var i = 0; i < items.length; i++)
        if (i == index)
          existing.copyWith(quantity: merged, maxQuantity: item.maxQuantity)
        else
          items[i],
    ]);
  }

  Cart setQuantity(String variantId, int quantity) {
    if (quantity <= 0) return remove(variantId);
    return Cart([
      for (final i in items)
        if (i.variantId == variantId)
          i.copyWith(quantity: _bounded(quantity, i.maxQuantity))
        else
          i,
    ]);
  }

  Cart remove(String variantId) =>
      Cart(items.where((i) => i.variantId != variantId).toList());

  static int _bounded(int value, int max) =>
      math.max(1, math.min(value, math.max(1, max)));

  @override
  List<Object?> get props => [items];
}
