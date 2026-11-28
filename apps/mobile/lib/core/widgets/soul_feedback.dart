import 'package:material_ui/material_ui.dart';

import '../theme/soul_theme.dart';
import '../theme/soul_tokens.dart';

enum SoulNoticeType { info, success, error }

/// In-app notification (floating snackbar) with a consistent look.
void showSoulNotice(
  BuildContext context,
  String message, {
  SoulNoticeType type = SoulNoticeType.info,
}) {
  final colors = context.soulColors;
  final (IconData icon, Color tint) = switch (type) {
    SoulNoticeType.info => (Icons.info_outline_rounded, colors.gold),
    SoulNoticeType.success => (Icons.check_circle_outline_rounded, colors.success),
    SoulNoticeType.error => (Icons.error_outline_rounded, colors.error),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: tint, size: 20),
            const SizedBox(width: SoulSpacing.md),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

/// Modal bottom sheet with the SOUL surface, drag handle and safe-area padding.
Future<T?> showSoulBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        left: SoulSpacing.xl,
        right: SoulSpacing.xl,
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + SoulSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(title, style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: SoulSpacing.lg),
          ],
          Flexible(child: builder(sheetContext)),
        ],
      ),
    ),
  );
}

/// Confirmation dialog. Resolves to `true` only when the user confirms.
Future<bool> showSoulConfirmDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  required String cancelLabel,
  String? message,
  bool destructive = false,
}) async {
  final colors = context.soulColors;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: message != null ? Text(message) : null,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          style: TextButton.styleFrom(foregroundColor: colors.textSecondary),
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(foregroundColor: destructive ? colors.error : colors.gold),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
