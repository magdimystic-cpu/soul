import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';

/// One onboarding page. Text comes from localization so RTL/LTR stay correct.
class OnboardingSlide {
  const OnboardingSlide({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) body;

  static final List<OnboardingSlide> all = [
    OnboardingSlide(
      icon: Icons.graphic_eq_rounded,
      title: (l) => l.onboardingTitle1,
      body: (l) => l.onboardingBody1,
    ),
    OnboardingSlide(
      icon: Icons.diversity_3_rounded,
      title: (l) => l.onboardingTitle2,
      body: (l) => l.onboardingBody2,
    ),
    OnboardingSlide(
      icon: Icons.shield_moon_outlined,
      title: (l) => l.onboardingTitle3,
      body: (l) => l.onboardingBody3,
    ),
  ];
}
