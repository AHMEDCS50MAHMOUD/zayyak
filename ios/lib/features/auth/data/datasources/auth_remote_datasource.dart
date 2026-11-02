import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/auth/data/models/app_user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AppUserModel> signIn({
    required String email,
    required String password,
  });

  Future<AppUserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  });

  Future<void> signOut();

  Future<AppUserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<AppUserModel> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final user = response.user;
    if (user == null) throw AuthException('تعذر تسجيل الدخول');
    return _fetchProfile(user.id);
  }

  @override
  Future<AppUserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'phone': phone},
    );
    final user = response.user;
    if (user == null || response.session == null) {
      throw AuthException('تحقق من بريدك الإلكتروني لتفعيل الحساب');
    }
    return _fetchProfile(user.id);
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<AppUserModel?> getCurrentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _fetchProfile(user.id);
  }

  Future<AppUserModel> _fetchProfile(String id) async {
    final row = await _client.from('profiles').select().eq('id', id).single();
    return AppUserModel.fromJson(row);
  }
}
