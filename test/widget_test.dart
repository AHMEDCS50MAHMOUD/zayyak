import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/app.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';

void main() {
  testWidgets('Zayyak app builds its router', (WidgetTester tester) async {
    final client = SupabaseClient('http://localhost:54321', 'test-key');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
        ],
        child: const ZayyakApp(),
      ),
    );
    await tester.pumpAndSettle();
    client.auth.stopAutoRefresh();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
