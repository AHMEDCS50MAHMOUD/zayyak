import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/coupons/data/models/coupon_model.dart';
import 'package:zayyak/features/coupons/domain/entities/coupon_draft.dart';

abstract interface class CouponsRemoteDataSource {
  Future<List<CouponModel>> getStoreCoupons(String storeId);

  Future<void> saveCoupon(CouponDraft draft);

  Future<void> deleteCoupon(String couponId);

  Future<void> setCouponActive({
    required String couponId,
    required bool isActive,
  });
}

/// Talks to the `coupons` table directly: Row Level Security limits a
/// store owner to their own coupons, and column permissions keep
/// `used_count` read-only.
class CouponsRemoteDataSourceImpl implements CouponsRemoteDataSource {
  const CouponsRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<List<CouponModel>> getStoreCoupons(String storeId) async {
    final rows = await _client
        .from('coupons')
        .select()
        .eq('store_id', storeId)
        .order('code');
    return rows.map(CouponModel.fromJson).toList();
  }

  @override
  Future<void> saveCoupon(CouponDraft draft) async {
    final values = {
      'code': draft.code,
      'type': draft.type.name,
      'value': draft.value,
      'min_order': draft.minOrder,
      'max_uses': draft.maxUses,
      'expires_at': draft.expiresAt?.toUtc().toIso8601String(),
      'is_active': draft.isActive,
    };

    final id = draft.id;
    if (id == null) {
      await _client.from('coupons').insert({
        'store_id': draft.storeId,
        ...values,
      });
    } else {
      await _client.from('coupons').update(values).eq('id', id);
    }
  }

  @override
  Future<void> deleteCoupon(String couponId) async {
    await _client.from('coupons').delete().eq('id', couponId);
  }

  @override
  Future<void> setCouponActive({
    required String couponId,
    required bool isActive,
  }) async {
    await _client
        .from('coupons')
        .update({'is_active': isActive}).eq('id', couponId);
  }
}
