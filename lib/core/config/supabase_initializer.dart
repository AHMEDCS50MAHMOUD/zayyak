import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/core/config/app_env.dart';

Future<void> initSupabase() async {
  await Supabase.initialize(
    url: AppEnv.supabaseUrl,
    publishableKey: AppEnv.supabaseKey,
  );
}