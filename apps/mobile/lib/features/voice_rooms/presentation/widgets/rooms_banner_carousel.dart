import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/soul_theme.dart';
import '../../../../core/theme/soul_tokens.dart';
import '../../../../core/widgets/soul_feedback.dart';

class _BannerData {
  const _BannerData(this.title, this.body, this.icon, this.colors);

  final String title;
  final String body;
  final IconData icon;
  final List<Color> colors;
}

/// Auto-advancing event banners at the top of the Explore tab (original SOUL artwork).
class RoomsBannerCarousel extends StatefulWidget {
  const RoomsBannerCarousel({super.key, this.interval = const Duration(seconds: 5)});

  final Duration interval;

  @override
  State<RoomsBannerCarousel> createState() => _RoomsBannerCarouselState();
}

class _RoomsBannerCarouselState extends State<RoomsBannerCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) => _advance());
  }

  void _advance() {
    if (!mounted || !_controller.hasClients) return;
    _controller.animateToPage((_page + 1) % 3, duration: SoulMotion.slow, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final banners = [
      _BannerData(l10n.bannerPkTitle, l10n.bannerPkBody, Icons.bolt_rounded,
          const [Color(0xFF2F5BFF), Color(0xFF7A2BD9), Color(0xFFFF3D5A)]),
      _BannerData(l10n.bannerFestTitle, l10n.bannerFestBody, Icons.auto_awesome_rounded,
          const [Color(0xFF302052), Color(0xFF6B4FA8), Color(0xFFB8934A)]),
      _BannerData(l10n.bannerGiftTitle, l10n.bannerGiftBody, Icons.card_giftcard_rounded,
          const [Color(0xFF8C2F4B), Color(0xFFD86F5A), Color(0xFFE6C77A)]),
    ];

    return Column(
      children: [
        SizedBox(
          height: 112,
          child: PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.lg),
              child: _Banner(
                data: banners[index],
                onTap: () => showSoulNotice(context, l10n.commonComingSoon),
              ),
            ),
          ),
        ),
        const SizedBox(height: SoulSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < banners.length; i++)
              AnimatedContainer(
                duration: SoulMotion.fast,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page ? colors.gold : colors.textSecondary.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(SoulRadius.pill),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.data, required this.onTap});

  final _BannerData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(SoulRadius.lg);
    return Material(
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: data.colors,
            ),
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                end: -10,
                top: -14,
                child: Icon(data.icon, size: 132, color: Colors.white.withValues(alpha: 0.18)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.lg, vertical: SoulSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      data.title,
                      style: text.titleLarge?.copyWith(
                        color: const Color(0xFFFFE7A8),
                        fontWeight: FontWeight.w800,
                        shadows: const [Shadow(color: Colors.black45, blurRadius: 6)],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.body,
                      style: text.bodySmall?.copyWith(color: Colors.white),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
