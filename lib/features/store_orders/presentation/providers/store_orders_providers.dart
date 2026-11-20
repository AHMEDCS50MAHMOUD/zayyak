import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/features/orders/domain/entities/order_status.dart';
import 'package:zayyak/features/store_orders/data/datasources/store_orders_remote_datasource.dart';
import 'package:zayyak/features/store_orders/data/repositories/store_orders_repository_impl.dart';
import 'package:zayyak/features/store_orders/domain/entities/store_order.dart';
import 'package:zayyak/features/store_orders/domain/repositories/order_status_updater.dart';
import 'package:zayyak/features/store_orders/domain/repositories/store_orders_reader.dart';
import 'package:zayyak/features/store_orders/domain/usecases/get_store_orders.dart';
import 'package:zayyak/features/store_orders/domain/usecases/update_order_status.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

final _storeOrdersRepositoryProvider = Provider<StoreOrdersRepositoryImpl>(
  (ref) => StoreOrdersRepositoryImpl(
    StoreOrdersRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

// One implementation, two narrow interfaces (ISP).
final storeOrdersReaderProvider = Provider<StoreOrdersReader>(
  (ref) => ref.watch(_storeOrdersRepositoryProvider),
);

final orderStatusUpdaterProvider = Provider<OrderStatusUpdater>(
  (ref) => ref.watch(_storeOrdersRepositoryProvider),
);

final getStoreOrdersUseCaseProvider = Provider<GetStoreOrders>(
  (ref) => GetStoreOrders(ref.watch(storeOrdersReaderProvider)),
);

final updateOrderStatusUseCaseProvider = Provider<UpdateOrderStatus>(
  (ref) => UpdateOrderStatus(ref.watch(orderStatusUpdaterProvider)),
);

/// Orders received by the signed-in owner's store.
final storeOrdersProvider = FutureProvider.autoDispose<List<StoreOrder>>((
  ref,
) async {
  final store = ref.watch(myStoreProvider).value;
  if (store == null) return const [];
  final result = await ref.watch(getStoreOrdersUseCaseProvider)(store.id);
  return result.getOrThrow();
});

const storeOrdersPageSize = 25;

final storeOrdersPageProvider = FutureProvider.autoDispose
    .family<List<StoreOrder>, ({OrderStatus? status, int offset})>((
      ref,
      page,
    ) async {
      final store = ref.watch(myStoreProvider).value;
      if (store == null) return const [];
      final result = await ref
          .watch(storeOrdersReaderProvider)
          .getStoreOrdersPage(
            store.id,
            status: page.status,
            offset: page.offset,
            limit: storeOrdersPageSize,
          );
      return result.getOrThrow();
    });
