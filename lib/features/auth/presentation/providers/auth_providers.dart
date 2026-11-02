import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:zayyak/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:zayyak/features/auth/domain/repositories/auth_repository.dart';
import 'package:zayyak/features/auth/domain/usecases/get_current_user.dart';
import 'package:zayyak/features/auth/domain/usecases/sign_in.dart';
import 'package:zayyak/features/auth/domain/usecases/sign_out.dart';
import 'package:zayyak/features/auth/domain/usecases/sign_up.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    AuthRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final signInUseCaseProvider = Provider<SignIn>(
  (ref) => SignIn(ref.watch(authRepositoryProvider)),
);

final signUpUseCaseProvider = Provider<SignUp>(
  (ref) => SignUp(ref.watch(authRepositoryProvider)),
);

final signOutUseCaseProvider = Provider<SignOut>(
  (ref) => SignOut(ref.watch(authRepositoryProvider)),
);

final getCurrentUserUseCaseProvider = Provider<GetCurrentUser>(
  (ref) => GetCurrentUser(ref.watch(authRepositoryProvider)),
);
