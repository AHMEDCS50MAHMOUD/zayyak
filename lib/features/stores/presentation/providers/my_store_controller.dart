import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';
import 'package:zayyak/features/stores/domain/usecases/register_store.dart';
import 'package:zayyak/features/stores/presentation/providers/store_providers.dart';

/// The signed-in store owner's store (null for customers / before applying).
class MyStoreController extends AsyncNotifier<Store?> {
  @override
  Future<Store?> build() async {
    final user = ref.watch(authControllerProvider).value;
    if (user == null || !user.isStoreOwner) return null;
    final result = await ref.read(getMyStoreUseCaseProvider)(const NoParams());
    return result.getOrElse((_) => null);
  }

  /// Returns an error message, or null on success.
  Future<String?> register({
    required String name,
    required String city,
    required String phone,
    String? whatsappNumber,
    String? description,
  }) async {
    final result = await ref.read(registerStoreUseCaseProvider)(
      RegisterStoreParams(
        name: name,
        city: city,
        phone: phone,
        whatsappNumber: whatsappNumber,
        description: description,
      ),
    );
    final failure = result.match<Failure?>((f) => f, (_) => null);
    if (failure != null) return failure.message;

    // The server just promoted the profile to store_owner.
    await ref.read(authControllerProvider.notifier).refreshUser();
    return null;
  }
}

final myStoreProvider =
    AsyncNotifierProvider<MyStoreController, Store?>(MyStoreController.new);
