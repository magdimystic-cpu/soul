import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../data/onboarding_store.dart';

/// Brand splash: animated mark + wordmark, then language → onboarding (first launch) or welcome.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key, this.duration = AppConstants.splashDuration});

  final Duration duration;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SoulMotion.slow * 2,
  )..forward();
  late final Animation<double> _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _continue);
  }

  void _continue() {
    if (!mounted) return;
    final store = ref.read(onboardingStoreProvider);
    context.go(switch (store) {
      _ when !store.isLanguageChosen => Routes.language,
      _ when !store.isCompleted => Routes.onboarding,
      _ => Routes.welcome,
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoulBackground(
        child: Center(
          child: FadeTransition(
            opacity: _controller,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(scale: _scale, child: const SoulLogo(size: 132)),
                const SizedBox(height: SoulSpacing.xl),
                const SoulWordmark(fontSize: 34),
                const SizedBox(height: SoulSpacing.sm),
                Text(context.l10n.tagline, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
