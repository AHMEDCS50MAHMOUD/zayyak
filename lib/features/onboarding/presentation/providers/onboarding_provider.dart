import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/features/onboarding/data/onboarding_prefs.dart';

/// True when onboarding has been completed and must not be shown again.
final onboardingDoneProvider = FutureProvider<bool>(
  (_) => OnboardingPrefs.isDone(),
);
