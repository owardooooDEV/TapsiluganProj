import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

OverlayEntry? _activeToastEntry;
Timer? _activeToastTimer;

/// Displays immediate, high-contrast feedback at the top of the screen
/// (below the AppBar) for ~1.5 seconds so it never covers Total, Clear Order,
/// or Complete Order buttons.
void showAppFeedback(
  BuildContext context,
  String message, {
  bool isWarning = false,
  bool isSuccess = false,
}) {
  _activeToastTimer?.cancel();
  _activeToastEntry?.remove();
  _activeToastEntry = null;

  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;

  final bg = isWarning
      ? AppTheme.warning
      : isSuccess
          ? AppTheme.success
          : AppTheme.secondary;

  final topOffset = MediaQuery.of(context).padding.top + 72;

  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) => Positioned(
      top: topOffset,
      left: AppTheme.spacingMd,
      right: AppTheme.spacingMd,
      child: IgnorePointer(
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 560),
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMd,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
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
                  Flexible(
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
          ),
        ),
      ),
    ),
  );

  _activeToastEntry = entry;
  overlay.insert(entry);

  _activeToastTimer = Timer(const Duration(milliseconds: 1500), () {
    if (_activeToastEntry == entry) {
      entry.remove();
      _activeToastEntry = null;
    }
  });
}
