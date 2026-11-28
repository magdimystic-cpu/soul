import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_states.dart';
import '../data/demo_notifications_repository.dart';
import '../domain/app_notification.dart';

final notificationsRepositoryProvider =
    Provider<NotificationsRepository>((ref) => DemoNotificationsRepository());

final notificationsProvider = FutureProvider<List<AppNotification>>(
  (ref) => ref.watch(notificationsRepositoryProvider).fetchNotifications(),
);

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          if (ref.watch(notificationsRepositoryProvider).isDemo)
            const Padding(padding: EdgeInsetsDirectional.only(end: 16), child: DemoBadge()),
        ],
      ),
      body: AsyncValueView<List<AppNotification>>(
        value: ref.watch(notificationsProvider),
        onRetry: () => ref.invalidate(notificationsProvider),
        data: (items) => items.isEmpty
            ? SoulEmptyState(icon: Icons.notifications_none_rounded, title: l10n.notificationsEmpty)
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: SoulSpacing.sm),
                itemCount: items.length,
                itemBuilder: (context, index) => _NotificationTile(item: items[index]),
              ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final AppNotification item;

  IconData get _icon => switch (item.type) {
        AppNotificationType.friendRequest => Icons.person_add_alt_1_rounded,
        AppNotificationType.roomStarted => Icons.graphic_eq_rounded,
        AppNotificationType.giftReceived => Icons.card_giftcard_rounded,
        AppNotificationType.eventReminder => Icons.event_rounded,
        AppNotificationType.system => Icons.info_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Container(
      color: item.read ? null : colors.purple.withValues(alpha: 0.25),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: SoulSpacing.lg, vertical: SoulSpacing.xs),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.brandGradient),
          child: Icon(_icon, color: colors.gold, size: 22),
        ),
        title: Text(item.title, style: text.titleMedium),
        subtitle: Text(item.body, style: text.bodyMedium),
        trailing: Text(DateFormat.Md(locale).format(item.createdAt), style: text.labelMedium),
      ),
    );
  }
}
