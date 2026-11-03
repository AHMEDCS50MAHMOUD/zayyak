import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:zayyak/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:zayyak/features/cart/domain/entities/cart.dart';
import 'package:zayyak/features/cart/domain/entities/cart_item.dart';
import 'package:zayyak/features/cart/domain/repositories/cart_repository.dart';
import 'package:zayyak/features/cart/domain/usecases/load_cart.dart';
import 'package:zayyak/features/cart/domain/usecases/save_cart.dart';

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => const CartRepositoryImpl(CartLocalDataSourceImpl()),
);

final loadCartUseCaseProvider = Provider<LoadCart>(
  (ref) => LoadCart(ref.watch(cartRepositoryProvider)),
);

final saveCartUseCaseProvider = Provider<SaveCart>(
  (ref) => SaveCart(ref.watch(cartRepositoryProvider)),
);

/// The signed-in user's cart, saved on the device after every change.
class CartController extends AsyncNotifier<Cart> {
  String? _userId;

  @override
  Future<Cart> build() async {
    _userId = ref.watch(authControllerProvider.select((a) => a.value?.id));
    final userId = _userId;
    if (userId == null) return const Cart();
    final result = await ref.read(loadCartUseCaseProvider)(userId);
    return result.getOrElse((_) => const Cart());
  }

  Future<void> _update(Cart Function(Cart cart) change) async {
    final next = change(state.value ?? const Cart());
    state = AsyncData(next);
    final userId = _userId;
    if (userId == null) return;
    await ref.read(saveCartUseCaseProvider)(
      SaveCartParams(userId: userId, cart: next),
    );
  }

  Future<void> add(CartItem item) => _update((c) => c.add(item));

  Future<void> setQuantity(String variantId, int quantity) =>
      _update((c) => c.setQuantity(variantId, quantity));

  Future<void> remove(String variantId) => _update((c) => c.remove(variantId));

  Future<void> clear() => _update((_) => const Cart());
}

final cartControllerProvider =
    AsyncNotifierProvider<CartController, Cart>(CartController.new);

/// Synchronous view of the cart (empty while loading).
final cartProvider = Provider<Cart>(
  (ref) => ref.watch(cartControllerProvider).value ?? const Cart(),
);
