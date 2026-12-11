import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/onboarding/data/onboarding_prefs.dart';
import 'package:zayyak/features/onboarding/presentation/providers/onboarding_provider.dart';

// ─── Page data ───────────────────────────────────────────────────────────────

class _OnboardPage {
  const _OnboardPage({
    required this.emoji,
    required this.accentColor,
    required this.headline,
    required this.body,
  });
  final String emoji;
  final Color accentColor;
  final String headline;
  final String body;
}

const _pages = [
  _OnboardPage(
    emoji: '✨',
    accentColor: Color(0xFFD4C4B0),
    headline: 'اكتشف أسلوبك الخاص',
    body: 'اكتشف أحدث صيحات الموضة من أفضل المحلات في مكان واحد.',
  ),
  _OnboardPage(
    emoji: '🏪',
    accentColor: Color(0xFFC8B8A0),
    headline: 'محلات أكتر، اختيارات أكتر',
    body: 'اكتشف المحلات القريبة منك وتصفح تشكيلاتها بسهولة.',
  ),
  _OnboardPage(
    emoji: '🛍️',
    accentColor: Color(0xFFA18D77),
    headline: 'اختياراتك، على مزاجك',
    body: 'اختار منتجاتك، حدد المقاس واللون، واستمتع بتجربة تسوق سهلة.',
  ),
];

// ─── Screen ──────────────────────────────────────────────────────────────────

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with TickerProviderStateMixin {
  final _ctrl = PageController();
  int _page = 0;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    await OnboardingPrefs.markDone();
    ref.invalidate(onboardingDoneProvider);
    if (mounted) context.go(AppRoutes.home);
  }

  void _next() {
    if (_page == _pages.length - 1) {
      _done();
      return;
    }
    _ctrl.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Stack(
          children: [
            // ── Pages ─────────────────────────────────────────────────────
            PageView.builder(
              controller: _ctrl,
              itemCount: _pages.length,
              onPageChanged: (index) => setState(() => _page = index),
              itemBuilder: (context, index) =>
                  _OnboardPageView(page: _pages[index], size: size),
            ),

            // ── Top: skip ─────────────────────────────────────────────────
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: AppSpacing.md,
              child: AnimatedOpacity(
                opacity: isLast ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: TextButton(
                  onPressed: isLast ? null : _done,
                  child: const Text(
                    'تخطي',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      color: AppColors.mutedText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),

            // ── Bottom bar ─────────────────────────────────────────────────
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  MediaQuery.of(context).padding.bottom + AppSpacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Dot indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _pages.length; i++)
                          _Dot(active: i == _page),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // CTA
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        child: FilledButton(
                          onPressed: _next,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.charcoal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                            ),
                          ),
                          child: Text(
                            isLast ? 'ابدأ التسوق' : 'التالي',
                            style: const TextStyle(
                              fontFamily: AppFonts.family,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Page view content ───────────────────────────────────────────────────────

class _OnboardPageView extends StatelessWidget {
  const _OnboardPageView({required this.page, required this.size});

  final _OnboardPage page;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        children: [
          SizedBox(height: size.height * 0.14),

          // Illustration area: large elegant shape with emoji
          Expanded(
            flex: 5,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: size.width * 0.72,
                decoration: BoxDecoration(
                  color: page.accentColor.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: AspectRatio(
                  aspectRatio: 0.9,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        page.emoji,
                        style: const TextStyle(fontSize: 72),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        width: 60,
                        height: 3,
                        decoration: BoxDecoration(
                          color: page.accentColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xl),
                Text(
                  page.headline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  page.body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedText,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),

          // Space for bottom bar (dots + button ≈ 180)
          const SizedBox(height: 180),
        ],
      ),
    );
  }
}

// ─── Dot indicator ───────────────────────────────────────────────────────────

class _Dot extends StatelessWidget {
  const _Dot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? AppColors.taupe : AppColors.border,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCircle),
      ),
    );
  }
}
