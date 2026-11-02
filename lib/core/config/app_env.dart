import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class AppEnv {
  static String get supabaseUrl => _require('SUPABASE_URL');
  static String get supabaseKey => _require('SUPABASE_PUBLISHABLE_KEY');

  static String _require(String key) {
    final value = dotenv.maybeGet(key);
    if (value == null || value.isEmpty) {
      throw StateError('Missing $key in .env');
    }
    return value;
  }
}