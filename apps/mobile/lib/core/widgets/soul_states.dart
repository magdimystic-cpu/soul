import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../errors/error_mapper.dart';
import '../localization/l10n.dart';
import '../theme/soul_theme.dart';
import '../theme/soul_tokens.dart';
import 'soul_button.dart';

/// Branded loading indicator, centered, with an accessible label.
class SoulLoading extends StatelessWidget {
  const SoulLoading({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: context.l10n.commonLoading,
        child: Padding(
          padding: EdgeInsets.all(compact ? SoulSpacing.md : SoulSpacing.xxl),
          child: SizedBox(
            width: compact ? 22 : 32,
            height: compact ? 22 : 32,
            child: const CircularProgressIndicator(strokeWidth: 2.6),
          ),
        ),
      ),
    );
  }
}

/// Empty state: icon, title, optional body and action.
class SoulEmptyState extends StatelessWidget {
  const SoulEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SoulSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.brandGradient),
              child: Icon(icon, size: 40, color: colors.gold),
            ),
            const SizedBox(height: SoulSpacing.xl),
            Text(title, style: text.titleLarge, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: SoulSpacing.sm),
              Text(message!, style: text.bodyMedium, textAlign: TextAlign.center),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: SoulSpacing.xl),
              SoulButton(label: actionLabel!, onPressed: onAction, expand: false),
            ],
          ],
        ),
      ),
    );
  }
}

/// Error state with a retry action. Message is localized from the [Failure] type.
class SoulErrorState extends StatelessWidget {
  const SoulErrorState({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SoulEmptyState(
      icon: Icons.cloud_off_rounded,
      title: failureMessage(mapError(error), l10n),
      actionLabel: onRetry != null ? l10n.commonRetry : null,
      onAction: onRetry,
    );
  }
}

/// Renders an [AsyncValue] with the design system's consistent loading/error states.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const SoulLoading(),
      error: (error, stack) => SoulErrorState(error: error, onRetry: onRetry),
    );
  }
}
