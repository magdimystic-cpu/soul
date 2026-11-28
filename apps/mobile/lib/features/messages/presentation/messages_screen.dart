import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_avatar.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../data/demo_messages_repository.dart';
import '../domain/conversation_preview.dart';

final messagesRepositoryProvider = Provider<MessagesRepository>((ref) => DemoMessagesRepository());

final inboxProvider = FutureProvider<List<ConversationPreview>>(
  (ref) => ref.watch(messagesRepositoryProvider).fetchInbox(),
);

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.messagesTitle),
        actions: [
          if (ref.watch(messagesRepositoryProvider).isDemo)
            const Padding(padding: EdgeInsetsDirectional.only(end: 16), child: DemoBadge()),
        ],
      ),
      body: AsyncValueView<List<ConversationPreview>>(
        value: ref.watch(inboxProvider),
        onRetry: () => ref.invalidate(inboxProvider),
        data: (conversations) => conversations.isEmpty
            ? SoulEmptyState(
                icon: Icons.chat_bubble_outline_rounded,
                title: l10n.messagesEmptyTitle,
                message: l10n.messagesEmptyBody,
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: SoulSpacing.sm),
                itemCount: conversations.length,
                separatorBuilder: (context, index) => const Divider(indent: 88),
                itemBuilder: (context, index) => _ConversationTile(conversation: conversations[index]),
              ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation});

  final ConversationPreview conversation;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = DateFormat.jm(locale).format(conversation.lastMessageAt);
    final unread = conversation.unreadCount > 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: SoulSpacing.lg, vertical: SoulSpacing.xs),
      leading: SoulAvatar(name: conversation.title, size: 52, online: conversation.isOnline),
      title: Text(conversation.title, style: text.titleMedium),
      subtitle: Text(
        conversation.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.bodyMedium?.copyWith(color: unread ? colors.textPrimary : colors.textSecondary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(time, style: text.labelMedium),
          const SizedBox(height: SoulSpacing.xs),
          if (unread)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: colors.gold, borderRadius: BorderRadius.circular(SoulRadius.pill)),
              child: Text(
                '${conversation.unreadCount}',
                style: TextStyle(color: colors.background, fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
      onTap: () => showSoulNotice(context, context.l10n.commonComingSoon),
    );
  }
}
