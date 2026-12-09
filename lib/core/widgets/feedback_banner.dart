import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Displays immediate, high-contrast feedback after user actions.
void showAppFeedback(
  BuildContext context,
  String message, {
  bool isWarning = false,
  bool isSuccess = false,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();

  final bg = isWarning
      ? AppTheme.warning
      : isSuccess
          ? AppTheme.success
          : AppTheme.secondary;

  messenger.showSnackBar(
    SnackBar(
      backgroundColor: bg,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(AppTheme.spacingMd),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: 14,
      ),
      content: Row(
        children: [
          Icon(
            isWarning
                ? Icons.warning_amber_rounded
                : isSuccess
                    ? Icons.check_circle_outline
                    : Icons.info_outline,
            color: Colors.white,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
