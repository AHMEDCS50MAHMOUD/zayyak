import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:zayyak/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:zayyak/features/orders/domain/entities/customer_order.dart';
import 'package:zayyak/features/orders/domain/repositories/customer_orders_repository.dart';
import 'package:zayyak/features/orders/domain/repositories/order_placer.dart';
import 'package:zayyak/features/orders/domain/usecases/cancel_order.dart';
import 'package:zayyak/features/orders/domain/usecases/get_my_orders.dart';
import 'package:zayyak/features/orders/domain/usecases/place_order.dart';

final _ordersRepositoryProvider = Provider<OrdersRepositoryImpl>(
  (ref) => OrdersRepositoryImpl(
    OrdersRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

// One implementation, two narrow interfaces (ISP).
final orderPlacerProvider = Provider<OrderPlacer>(
  (ref) => ref.watch(_ordersRepositoryProvider),
);

final customerOrdersRepositoryProvider = Provider<CustomerOrdersRepository>(
  (ref) => ref.watch(_ordersRepositoryProvider),
);

final placeOrderUseCaseProvider = Provider<PlaceOrder>(
  (ref) => PlaceOrder(ref.watch(orderPlacerProvider)),
);

final getMyOrdersUseCaseProvider = Provider<GetMyOrders>(
  (ref) => GetMyOrders(ref.watch(customerOrdersRepositoryProvider)),
);

final cancelOrderUseCaseProvider = Provider<CancelOrder>(
  (ref) => CancelOrder(ref.watch(customerOrdersRepositoryProvider)),
);

final myOrdersProvider = FutureProvider.autoDispose<List<CustomerOrder>>(
  (ref) async {
    final result = await ref.watch(getMyOrdersUseCaseProvider)(const NoParams());
    return result.getOrThrow();
  },
);
