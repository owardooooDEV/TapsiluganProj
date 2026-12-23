import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum ActionButtonVariant { primary, secondary, success, warning, danger, outlined }

/// High-contrast, accessible button with a mandatory text label.
/// Enforces >= 56dp touch height (or 64dp for primary emphasis).
class LabeledActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final ActionButtonVariant variant;
  final double minHeight;
  final bool expand;

  const LabeledActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = ActionButtonVariant.primary,
    this.minHeight = AppTheme.minTouchTarget,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, borderColor) = switch (variant) {
      ActionButtonVariant.primary => (
          AppTheme.primary,
          Colors.white,
          AppTheme.primary,
        ),
      ActionButtonVariant.secondary => (
          AppTheme.secondary,
          Colors.white,
          AppTheme.secondary,
        ),
      ActionButtonVariant.success => (
          AppTheme.success,
          Colors.white,
          AppTheme.success,
        ),
      ActionButtonVariant.warning => (
          AppTheme.warning,
          Colors.white,
          AppTheme.warning,
        ),
      ActionButtonVariant.danger => (
          AppTheme.danger,
          Colors.white,
          AppTheme.danger,
        ),
      ActionButtonVariant.outlined => (
          AppTheme.surface,
          AppTheme.ink,
          AppTheme.borderStrong,
        ),
    };

    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: AppTheme.surfaceMuted,
        disabledForegroundColor: AppTheme.inkMuted,
        elevation: 0,
        minimumSize: Size(expand ? double.infinity : minHeight, minHeight),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        side: BorderSide(
          color: onPressed == null ? AppTheme.border : borderColor,
          width: AppTheme.borderWidth,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 24),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
