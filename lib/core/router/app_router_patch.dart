// ─────────────────────────────────────────────────────────────────────────────
// PATCH — add these changes to your existing app_router.dart
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. New import (top of file):
//    import 'package:zayyak/features/onboarding/presentation/providers/onboarding_provider.dart';
//    import 'package:zayyak/features/onboarding/presentation/screens/onboarding_screen.dart';
//
// 2. New constant in AppRoutes:
//    static const onboarding = '/onboarding';
//
// 3. Inside the Provider<GoRouter> body, add this listener
//    right after the myStoreProvider listener:
//    ref.listen(onboardingDoneProvider, (previous, next) => refresh.value++);
//
// 4. Inside the redirect() function, add this block
//    BEFORE "if (auth.isLoading)":
//
//    final onboardingDone = ref.read(onboardingDoneProvider).value ?? true;
//    if (!onboardingDone && location != AppRoutes.onboarding) {
//      return AppRoutes.onboarding;
//    }
//
// 5. Add this route in the routes list (put it first, before splash):
//    GoRoute(
//      path: AppRoutes.onboarding,
//      builder: (context, state) => const OnboardingScreen(),
//    ),
//
// ─────────────────────────────────────────────────────────────────────────────
