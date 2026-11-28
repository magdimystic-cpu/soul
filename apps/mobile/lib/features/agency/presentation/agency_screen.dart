import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_card.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_text_field.dart';
import '../../authentication/domain/auth_validators.dart';
import '../../authentication/presentation/auth_form_support.dart';
import '../data/pending_agency_repository.dart';
import '../domain/agency_application.dart';

final agencyRepositoryProvider = Provider<AgencyRepository>((ref) => const PendingAgencyRepository());

class AgencyScreen extends ConsumerStatefulWidget {
  const AgencyScreen({super.key});

  @override
  ConsumerState<AgencyScreen> createState() => _AgencyScreenState();
}

class _AgencyScreenState extends ConsumerState<AgencyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _agencyId = TextEditingController();
  final _about = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _agencyId.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    setState(() => _sending = true);
    try {
      await ref
          .read(agencyRepositoryProvider)
          .apply(AgencyApplication(agencyId: _agencyId.text, about: _about.text));
    } catch (_) {
      if (mounted) showSoulNotice(context, l10n.agencyPhaseNotice);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.agencyTitle)),
      body: ListView(
        padding: const EdgeInsets.all(SoulSpacing.lg),
        children: [
          SoulCard(
            gradient: true,
            child: Row(
              children: [
                Icon(Icons.apartment_rounded, color: colors.gold, size: 36),
                const SizedBox(width: SoulSpacing.md),
                Expanded(child: Text(l10n.agencyIntro, style: text.bodyLarge)),
              ],
            ),
          ),
          const SizedBox(height: SoulSpacing.xl),
          Form(
            key: _formKey,
            child: Column(
              children: [
                SoulTextField(
                  label: l10n.agencyCode,
                  controller: _agencyId,
                  prefixIcon: Icons.tag_rounded,
                  keyboardType: TextInputType.number,
                  forceLtr: true,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(12)],
                  validator: (v) => authErrorText(l10n, AuthValidators.requiredText(v)),
                ),
                const SizedBox(height: SoulSpacing.lg),
                SoulTextField(
                  label: l10n.agencyReason,
                  controller: _about,
                  prefixIcon: Icons.edit_note_rounded,
                  validator: (v) => authErrorText(l10n, AuthValidators.requiredText(v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: SoulSpacing.xl),
          SoulButton(label: l10n.agencySubmit, loading: _sending, onPressed: _submit),
        ],
      ),
    );
  }
}
