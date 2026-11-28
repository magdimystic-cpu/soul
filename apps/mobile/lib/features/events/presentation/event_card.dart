import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_card.dart';
import '../data/demo_events_repository.dart';
import '../domain/community_event.dart';

final eventsRepositoryProvider = Provider<EventsRepository>((ref) => DemoEventsRepository());

final upcomingEventsProvider = FutureProvider<List<CommunityEvent>>(
  (ref) => ref.watch(eventsRepositoryProvider).fetchUpcoming(),
);

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event});

  final CommunityEvent event;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.MMMEd(locale).add_jm().format(event.startsAt);

    return SoulCard(
      gradient: true,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.background.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(SoulRadius.md),
            ),
            child: Icon(Icons.event_rounded, color: colors.gold),
          ),
          const SizedBox(width: SoulSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('$date · ${event.organizerName}', style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
