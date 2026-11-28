import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';
import '../data/onboarding_store.dart';
import '../domain/onboarding_slide.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;

  bool get _isLast => _page == OnboardingSlide.all.length - 1;

  Future<void> _finish() async {
    await ref.read(onboardingStoreProvider).markCompleted();
    if (mounted) context.go(Routes.welcome);
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _pageController.nextPage(duration: SoulMotion.normal, curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SoulBackground(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsets.all(SoulSpacing.sm),
                  child: TextButton(onPressed: _finish, child: Text(l10n.commonSkip)),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: OnboardingSlide.all.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    final slide = OnboardingSlide.all[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.xxl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: colors.brandGradient,
                              border: Border.all(color: colors.gold.withValues(alpha: 0.35), width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.purpleGlow.withValues(alpha: 0.45),
                                  blurRadius: 60,
                                ),
                              ],
                            ),
                            child: Icon(slide.icon, size: 84, color: colors.gold),
                          ),
                          const SizedBox(height: SoulSpacing.xxxl),
                          Text(slide.title(l10n), style: text.headlineMedium, textAlign: TextAlign.center),
                          const SizedBox(height: SoulSpacing.md),
                          Text(slide.body(l10n), style: text.bodyLarge?.copyWith(color: colors.textSecondary), textAlign: TextAlign.center),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < OnboardingSlide.all.length; i++)
                    AnimatedContainer(
                      duration: SoulMotion.normal,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? colors.gold : colors.border,
                        borderRadius: BorderRadius.circular(SoulRadius.pill),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(SoulSpacing.xl),
                child: SoulButton(
                  label: _isLast ? l10n.commonContinue : l10n.commonNext,
                  onPressed: _next,
                ),
              ),
              const SoulWordmark(fontSize: 14),
              const SizedBox(height: SoulSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
