import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/features/coupons/data/datasources/coupons_remote_datasource.dart';
import 'package:zayyak/features/coupons/data/repositories/coupons_repository_impl.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon.dart';
import 'package:zayyak/features/coupons/domain/repositories/coupon_reader.dart';
import 'package:zayyak/features/coupons/domain/repositories/coupon_writer.dart';
import 'package:zayyak/features/coupons/domain/usecases/delete_coupon.dart';
import 'package:zayyak/features/coupons/domain/usecases/get_store_coupons.dart';
import 'package:zayyak/features/coupons/domain/usecases/save_coupon.dart';
import 'package:zayyak/features/coupons/domain/usecases/set_coupon_active.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

final _couponsRepositoryProvider = Provider<CouponsRepositoryImpl>(
  (ref) => CouponsRepositoryImpl(
    CouponsRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

// One implementation, two narrow interfaces (ISP).
final couponReaderProvider = Provider<CouponReader>(
  (ref) => ref.watch(_couponsRepositoryProvider),
);

final couponWriterProvider = Provider<CouponWriter>(
  (ref) => ref.watch(_couponsRepositoryProvider),
);

final getStoreCouponsUseCaseProvider = Provider<GetStoreCoupons>(
  (ref) => GetStoreCoupons(ref.watch(couponReaderProvider)),
);

final saveCouponUseCaseProvider = Provider<SaveCoupon>(
  (ref) => SaveCoupon(ref.watch(couponWriterProvider)),
);

final deleteCouponUseCaseProvider = Provider<DeleteCoupon>(
  (ref) => DeleteCoupon(ref.watch(couponWriterProvider)),
);

final setCouponActiveUseCaseProvider = Provider<SetCouponActive>(
  (ref) => SetCouponActive(ref.watch(couponWriterProvider)),
);

/// Coupons of the signed-in owner's store.
final storeCouponsProvider = FutureProvider.autoDispose<List<Coupon>>(
  (ref) async {
    final store = ref.watch(myStoreProvider).value;
    if (store == null) return const [];
    final result = await ref.watch(getStoreCouponsUseCaseProvider)(store.id);
    return result.getOrThrow();
  },
);
