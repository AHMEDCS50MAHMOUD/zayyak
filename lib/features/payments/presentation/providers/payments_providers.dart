import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/features/payments/data/datasources/payments_remote_datasource.dart';
import 'package:zayyak/features/payments/data/repositories/payment_repository_impl.dart';
import 'package:zayyak/features/payments/domain/repositories/payment_repository.dart';
import 'package:zayyak/features/payments/domain/usecases/set_payment_status.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => PaymentRepositoryImpl(
    PaymentsRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final setPaymentStatusUseCaseProvider = Provider<SetPaymentStatus>(
  (ref) => SetPaymentStatus(ref.watch(paymentRepositoryProvider)),
);
