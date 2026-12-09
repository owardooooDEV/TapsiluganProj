import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'labeled_action_button.dart';

/// Shows an unmistakable confirmation dialog with large Yes/No buttons.
Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String yesLabel,
  required String noLabel,
  bool isDestructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        title: Text(title),
        content: Text(message),
        actions: [
          Row(
            children: [
              Expanded(
                child: LabeledActionButton(
                  label: noLabel,
                  variant: ActionButtonVariant.outlined,
                  minHeight: AppTheme.primaryButtonHeight,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Expanded(
                child: LabeledActionButton(
                  label: yesLabel,
                  variant: isDestructive
                      ? ActionButtonVariant.danger
                      : ActionButtonVariant.primary,
                  minHeight: AppTheme.primaryButtonHeight,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
  return result ?? false;
}
