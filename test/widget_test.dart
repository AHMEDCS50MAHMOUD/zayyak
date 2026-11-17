import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/app.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/features/onboarding/presentation/providers/onboarding_provider.dart';

void main() {
  testWidgets('shows onboarding before authentication on first launch',
      (WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = SupabaseClient('http://localhost:54321', 'test-key');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          onboardingDoneProvider.overrideWith((ref) async => false),
        ],
        child: const ZayyakApp(),
      ),
    );
    await tester.pumpAndSettle();
    client.auth.stopAutoRefresh();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('اكتشف أسلوبك الخاص'), findsOneWidget);
  });
}
