import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_avatar.dart';
import '../../../core/widgets/soul_badges.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../../gifts/domain/gift_send.dart';
import '../../gifts/presentation/gift_sheet.dart';
import '../../store/data/demo_store_repository.dart';
import '../data/demo_room_activity.dart';
import '../domain/room_message.dart';
import '../domain/voice_room.dart';
import 'rooms_providers.dart';
import 'widgets/mic_seat_grid.dart';

final roomActivitySourceProvider = Provider<RoomActivitySource>((ref) => DemoRoomActivity());

/// Inside a live room: stage with framed mic seats, live chat, VIP entrance banners,
/// full-screen gift animation and the bottom action bar. Audio arrives in the voice phase.
class RoomLiveScreen extends ConsumerWidget {
  const RoomLiveScreen({super.key, required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = ref.watch(roomDetailsProvider(roomId));
    return Scaffold(
      backgroundColor: context.soulColors.background,
      body: AsyncValueView<VoiceRoom?>(
        value: room,
        onRetry: () => ref.invalidate(roomDetailsProvider(roomId)),
        data: (data) => data == null
            ? SoulEmptyState(icon: Icons.search_off_rounded, title: context.l10n.roomsNotFound)
            : _LiveRoom(room: data, activity: ref.watch(roomActivitySourceProvider)),
      ),
    );
  }
}

class _LiveRoom extends StatefulWidget {
  const _LiveRoom({required this.room, required this.activity});

  final VoiceRoom room;
  final RoomActivitySource activity;

  @override
  State<_LiveRoom> createState() => _LiveRoomState();
}

class _LiveRoomState extends State<_LiveRoom> {
  final List<RoomMessage> _messages = [];
  final _input = TextEditingController();
  Timer? _chatTimer;
  Timer? _entryTimer;
  RoomMessage? _entrance;
  RoomMessage? _giftShow;
  bool _micOn = false;
  int _localId = 0;

  @override
  void initState() {
    super.initState();
    _chatTimer = Timer.periodic(const Duration(seconds: 4), (_) => _add(widget.activity.nextChatMessage()));
    _entryTimer = Timer.periodic(const Duration(seconds: 11), (_) => _showEntrance(widget.activity.nextEntrance()));
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) _showEntrance(widget.activity.nextEntrance());
    });
  }

  @override
  void dispose() {
    _chatTimer?.cancel();
    _entryTimer?.cancel();
    _input.dispose();
    super.dispose();
  }

  void _add(RoomMessage message) {
    if (!mounted) return;
    setState(() {
      _messages.insert(0, message);
      if (_messages.length > 60) _messages.removeLast();
    });
  }

  void _showEntrance(RoomMessage entry) {
    if (!mounted) return;
    _add(entry);
    setState(() => _entrance = entry);
    Future<void>.delayed(const Duration(milliseconds: 3200), () {
      if (mounted && identical(_entrance, entry)) setState(() => _entrance = null);
    });
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    _add(RoomMessage(
      id: 'local-${_localId++}',
      kind: RoomMessageKind.text,
      senderName: context.l10n.roomYou,
      vipLevel: 3,
      level: 12,
      text: text,
    ));
  }

  List<GiftRecipient> get _recipients => [
        for (var i = 0; i < widget.room.speakers.length; i++)
          GiftRecipient(
            id: widget.room.speakers[i].id,
            displayName: widget.room.speakers[i].displayName,
            seat: i + 1,
            frameId: widget.room.speakers[i].frameId,
          ),
      ];

  void _sendGift(GiftSendRequest request) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final gift = request.gift;
    final receiver = switch (request.target) {
      GiftTarget.allInRoom => l10n.giftsAllRoom,
      GiftTarget.allOnMic => l10n.giftsAllMic,
      GiftTarget.selected => request.recipients.map((r) => r.displayName).join('، '),
    };
    final name = gift.localizedName(language);
    final message = RoomMessage(
      id: 'gift-${_localId++}',
      kind: RoomMessageKind.gift,
      senderName: context.l10n.roomYou,
      vipLevel: 3,
      level: 12,
      giftEmoji: gift.emoji,
      giftName: request.quantity > 1 ? '$name ×${request.quantity}' : name,
      receiverName: receiver,
    );
    _add(message);
    setState(() => _giftShow = message);
    Future<void>.delayed(const Duration(milliseconds: 2600), () {
      if (mounted && identical(_giftShow, message)) setState(() => _giftShow = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final room = widget.room;

    return Stack(
      children: [
        const Positioned.fill(child: _RoomBackdrop()),
        SafeArea(
          child: Column(
            children: [
              _RoomHeader(room: room, isDemo: widget.activity.isDemo),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.sm),
                child: MicSeatGrid(
                  room: room,
                  onDark: true,
                  frameOf: DemoStoreRepository.byId,
                  onSeatTap: (_) => showSoulNotice(context, l10n.roomsJoinPhaseNotice),
                ),
              ),
              const SizedBox(height: SoulSpacing.sm),
              Expanded(child: _ChatList(messages: _messages, welcome: l10n.roomWelcome)),
              _BottomBar(
                controller: _input,
                micOn: _micOn,
                onSend: _send,
                onMic: () {
                  setState(() => _micOn = !_micOn);
                  showSoulNotice(context, l10n.roomsJoinPhaseNotice);
                },
                onGift: () => showGiftSheet(
                  context,
                  recipients: _recipients,
                  roomAudienceCount: room.audienceCount,
                  onSend: _sendGift,
                ),
              ),
            ],
          ),
        ),
        // VIP entrance banner slides in from the start edge.
        PositionedDirectional(
          top: MediaQuery.paddingOf(context).top + 118,
          start: 0,
          end: 0,
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: SoulMotion.slow,
              transitionBuilder: (child, animation) {
                final rtl = Directionality.of(context) == TextDirection.rtl;
                return SlideTransition(
                  position: Tween(begin: Offset(rtl ? 1 : -1, 0), end: Offset.zero).animate(animation),
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: _entrance == null
                  ? const SizedBox.shrink(key: ValueKey('no-entrance'))
                  : _EntranceBanner(key: ValueKey(_entrance!.id), entry: _entrance!),
            ),
          ),
        ),
        // Full-screen gift animation.
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: SoulMotion.slow,
              child: _giftShow == null
                  ? const SizedBox.shrink(key: ValueKey('no-gift'))
                  : _GiftAnimation(key: ValueKey(_giftShow!.id), message: _giftShow!),
            ),
          ),
        ),
      ],
    );
  }
}

/// Original SOUL room background: night gradient, glow and soft sparkles.
class _RoomBackdrop extends StatelessWidget {
  const _RoomBackdrop();

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.purple, colors.background, const Color(0xFF0A0814)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            left: -60,
            right: -60,
            child: Container(
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [colors.purpleGlow.withValues(alpha: 0.55), Colors.transparent],
                ),
              ),
            ),
          ),
          for (final (x, y, s) in const [
            (0.08, 0.05, 10.0), (0.85, 0.08, 14.0), (0.62, 0.18, 8.0), (0.2, 0.32, 9.0),
            (0.92, 0.4, 11.0), (0.1, 0.55, 7.0), (0.75, 0.62, 9.0), (0.45, 0.48, 6.0),
          ])
            Align(
              alignment: Alignment(x * 2 - 1, y * 2 - 1),
              child: Icon(Icons.auto_awesome, size: s, color: colors.gold.withValues(alpha: 0.35)),
            ),
        ],
      ),
    );
  }
}

class _RoomHeader extends StatelessWidget {
  const _RoomHeader({required this.room, required this.isDemo});

  final VoiceRoom room;
  final bool isDemo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final top = room.speakers.take(3).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(SoulSpacing.sm, SoulSpacing.xs, SoulSpacing.sm, SoulSpacing.sm),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: l10n.roomLeave,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(SoulRadius.md),
                  gradient: colors.goldGradient,
                ),
                alignment: Alignment.center,
                child: Text(room.title.characters.first, style: TextStyle(color: colors.background, fontWeight: FontWeight.w800, fontSize: 18)),
              ),
              const SizedBox(width: SoulSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    Text(
                      l10n.roomIdLabel(room.displayId),
                      textDirection: TextDirection.ltr,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 11),
                    ),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 12)),
                onPressed: () => showSoulNotice(context, l10n.commonComingSoon),
                child: Text(l10n.roomFollow, style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: SoulSpacing.sm),
          Row(
            children: [
              const SizedBox(width: SoulSpacing.sm),
              // Top supporters.
              for (var i = 0; i < top.length; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      SoulAvatar(name: top[i].displayName, size: 28),
                      PositionedDirectional(
                        top: -6,
                        start: -2,
                        child: Text(const ['🥇', '🥈', '🥉'][i], style: const TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              if (isDemo) ...[const DemoBadge(), const SizedBox(width: SoulSpacing.sm)],
              _Chip(icon: Icons.emoji_events_rounded, text: '${room.listenerCount * 731}'),
              const SizedBox(width: SoulSpacing.xs),
              _Chip(icon: Icons.person_rounded, text: '${room.listenerCount}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(SoulRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colors.gold),
          const SizedBox(width: 3),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ChatList extends StatelessWidget {
  const _ChatList({required this.messages, required this.welcome});

  final List<RoomMessage> messages;
  final String welcome;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final l10n = context.l10n;
    return ShaderMask(
      // Fade the oldest lines out at the top edge.
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.black],
        stops: [0, 0.12],
      ).createShader(rect),
      blendMode: BlendMode.dstIn,
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.md, vertical: SoulSpacing.sm),
        itemCount: messages.length + 1,
        itemBuilder: (context, index) {
          if (index == messages.length) {
            return _Bubble(
              color: colors.gold.withValues(alpha: 0.18),
              child: Text(welcome, style: TextStyle(color: colors.gold, fontSize: 12)),
            );
          }
          final m = messages[index];
          final header = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LevelBadge(level: m.level),
              const SizedBox(width: 4),
              if (m.vipLevel > 0) ...[VipBadge(level: m.vipLevel), const SizedBox(width: 4)],
              Flexible(
                child: Text(
                  m.senderName,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: m.vipLevel >= 5 ? colors.gold : Colors.white.withValues(alpha: 0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
          return switch (m.kind) {
            RoomMessageKind.entry => _Bubble(
                color: colors.purpleGlow.withValues(alpha: 0.35),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(child: header),
                  const SizedBox(width: 6),
                  Text(l10n.roomEntered, style: const TextStyle(color: Colors.white, fontSize: 12)),
                ]),
              ),
            RoomMessageKind.gift => _Bubble(
                color: colors.gold.withValues(alpha: 0.22),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  header,
                  const SizedBox(height: 2),
                  Text(
                    '${l10n.roomGiftLine(m.giftName ?? '', m.receiverName ?? '')} ${m.giftEmoji ?? ''}',
                    style: TextStyle(color: colors.gold, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ]),
              ),
            _ => _Bubble(
                color: Colors.black.withValues(alpha: 0.32),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  header,
                  const SizedBox(height: 2),
                  Text(m.text, style: const TextStyle(color: Colors.white, fontSize: 13)),
                ]),
              ),
          };
        },
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(SoulRadius.md)),
        child: child,
      ),
    );
  }
}

class _EntranceBanner extends StatelessWidget {
  const _EntranceBanner({super.key, required this.entry});

  final RoomMessage entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = VipBadge.colorsFor(entry.vipLevel);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsetsDirectional.only(end: 48),
        padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 18, 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [...colors.map((c) => c.withValues(alpha: 0.95)), Colors.transparent]),
          borderRadius: const BorderRadiusDirectional.horizontal(end: Radius.circular(40)),
          boxShadow: [BoxShadow(color: colors.first.withValues(alpha: 0.5), blurRadius: 18)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('✨', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            VipBadge(level: entry.vipLevel),
            const SizedBox(width: 6),
            Text(
              '${entry.senderName} ${l10n.roomEntered}',
              style: const TextStyle(color: Color(0xFF100D20), fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// Big, glowing gift in the middle of the screen with a short scale/rotate animation.
class _GiftAnimation extends StatelessWidget {
  const _GiftAnimation({super.key, required this.message});

  final RoomMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final l10n = context.l10n;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Container(
        color: Colors.black.withValues(alpha: 0.35 * t.clamp(0.0, 1.0)),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: 0.3 + 0.7 * t,
              child: Container(
                width: 220,
                height: 220,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [colors.gold.withValues(alpha: 0.55), Colors.transparent]),
                ),
                child: Text(message.giftEmoji ?? '🎁', style: const TextStyle(fontSize: 120)),
              ),
            ),
            Opacity(
              opacity: t.clamp(0.0, 1.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: colors.brandGradient,
                  borderRadius: BorderRadius.circular(SoulRadius.pill),
                  border: Border.all(color: colors.gold.withValues(alpha: 0.6)),
                ),
                child: Text(
                  '${message.senderName} ${l10n.roomGiftLine(message.giftName ?? '', message.receiverName ?? '')}',
                  style: TextStyle(color: colors.gold, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.controller,
    required this.micOn,
    required this.onSend,
    required this.onMic,
    required this.onGift,
  });

  final TextEditingController controller;
  final bool micOn;
  final VoidCallback onSend;
  final VoidCallback onMic;
  final VoidCallback onGift;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final l10n = context.l10n;
    Widget round(IconData icon, VoidCallback onTap, {Color? bg, Color? fg, String? tooltip}) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 6),
          child: Material(
            color: bg ?? Colors.black.withValues(alpha: 0.4),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: tooltip,
              onPressed: onTap,
              icon: Icon(icon, color: fg ?? Colors.white, size: 22),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(SoulSpacing.md, SoulSpacing.xs, SoulSpacing.md, SoulSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.roomSaySomething,
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
                filled: true,
                fillColor: Colors.black.withValues(alpha: 0.4),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(SoulRadius.pill), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(SoulRadius.pill), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SoulRadius.pill),
                  borderSide: BorderSide(color: colors.gold.withValues(alpha: 0.6)),
                ),
                suffixIcon: IconButton(
                  onPressed: onSend,
                  icon: Icon(Icons.send_rounded, color: colors.gold, size: 20),
                ),
              ),
            ),
          ),
          round(micOn ? Icons.mic_rounded : Icons.mic_off_rounded, onMic,
              bg: micOn ? colors.success : null, tooltip: l10n.roomsSpeakers),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: GestureDetector(
              onTap: onGift,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: colors.goldGradient,
                  boxShadow: [BoxShadow(color: colors.gold.withValues(alpha: 0.5), blurRadius: 14)],
                ),
                child: Semantics(
                  button: true,
                  label: l10n.giftsTitle,
                  child: Icon(Icons.card_giftcard_rounded, color: colors.background),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
