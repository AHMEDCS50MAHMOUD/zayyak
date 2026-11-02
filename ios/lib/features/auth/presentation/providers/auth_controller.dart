import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/auth/domain/entities/app_user.dart';
import 'package:zayyak/features/auth/domain/usecases/sign_in.dart';
import 'package:zayyak/features/auth/domain/usecases/sign_up.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_providers.dart';

/// Holds the signed-in user (null = signed out).
/// Action methods return an error message, or null on success.
class AuthController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final result =
        await ref.read(getCurrentUserUseCaseProvider)(const NoParams());
    return result.getOrElse((_) => null);
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final result = await ref.read(signInUseCaseProvider)(
      SignInParams(email: email, password: password),
    );
    return result.match<String?>((failure) => failure.message, (user) {
      state = AsyncData(user);
      return null;
    });
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    final result = await ref.read(signUpUseCaseProvider)(
      SignUpParams(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
      ),
    );
    return result.match<String?>((failure) => failure.message, (user) {
      state = AsyncData(user);
      return null;
    });
  }

  /// Re-reads the profile (e.g. after the role changed on the server).
  Future<void> refreshUser() async {
    final result =
        await ref.read(getCurrentUserUseCaseProvider)(const NoParams());
    result.match<void>((_) {}, (user) => state = AsyncData(user));
  }

  Future<void> signOut() async {
    await ref.read(signOutUseCaseProvider)(const NoParams());
    state = const AsyncData(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AppUser?>(AuthController.new);
