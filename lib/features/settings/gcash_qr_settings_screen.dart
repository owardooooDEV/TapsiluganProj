import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feedback_banner.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../core/widgets/meal_photo_widget.dart';
import '../../data/repositories/repository_providers.dart';
import '../../data/repositories/supabase_storage_service.dart';

/// Shows the uploaded GCash QR image in a high-contrast dialog so a customer
/// can scan it directly from the screen.
Future<void> showGcashQrDialog(BuildContext context, WidgetRef ref) {
  final strings = ref.read(appStringsProvider);
  final qrPath = ref.read(gcashQrPathProvider);

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(strings.gcashQrTitle),
        content: SizedBox(
          width: 340,
          child: qrPath == null
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppTheme.spacingMd,
                  ),
                  child: Text(
                    strings.noGcashQrMessage,
                    style: Theme.of(dialogContext).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 300,
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTheme.spacingXs),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(
                          color: AppTheme.borderStrong,
                          width: AppTheme.borderWidth,
                        ),
                      ),
                      child: MealPhotoWidget(
                        path: qrPath,
                        fit: BoxFit.contain,
                        fallback: Center(
                          child: Text(
                            strings.noGcashQrMessage,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        actions: [
          LabeledActionButton(
            label: strings.closeButton,
            variant: ActionButtonVariant.primary,
            expand: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      );
    },
  );
}

/// Simple Settings screen containing only the optional GCash QR upload.
class GcashQrSettingsScreen extends ConsumerWidget {
  const GcashQrSettingsScreen({super.key});

  Future<void> _pickQrImage(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final strings = ref.read(appStringsProvider);
    final picker = ImagePicker();
    try {
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 90,
      );
      if (file != null) {
        final uploadedUrl = await SupabaseStorageService.uploadImage(
          file,
          folder: 'settings',
        );
        ref.read(gcashQrPathProvider.notifier).setPath(uploadedUrl);
        if (context.mounted) {
          showAppFeedback(
            context,
            strings.gcashQrSavedFeedback,
            isSuccess: true,
          );
        }
      }
    } catch (_) {
      // Ignore if gallery/camera is unavailable on current platform.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final qrPath = ref.watch(gcashQrPathProvider);

    return Scaffold(
      appBar: AppBar(title: Text(strings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.gcashQrSettingsTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppTheme.spacingXs),
                  Text(
                    strings.gcashQrSettingsSubtitle,
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppTheme.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  if (qrPath != null) ...[
                    Container(
                      height: 280,
                      padding: const EdgeInsets.all(AppTheme.spacingXs),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(
                          color: AppTheme.borderStrong,
                          width: AppTheme.borderWidth,
                        ),
                      ),
                      child: MealPhotoWidget(
                        path: qrPath,
                        fit: BoxFit.contain,
                        fallback: Center(
                          child: Text(strings.gcashQrEmptyNote),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingMd),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spacingLg),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceMuted,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(
                          color: AppTheme.border,
                          width: AppTheme.borderWidth,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.qr_code_2,
                            size: 64,
                            color: AppTheme.inkMuted,
                          ),
                          const SizedBox(height: AppTheme.spacingXs),
                          Text(
                            strings.gcashQrEmptyNote,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              color: AppTheme.inkMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingMd),
                  ],
                  LabeledActionButton(
                    label: qrPath == null
                        ? strings.uploadGcashQrButton
                        : strings.replaceGcashQrButton,
                    icon: Icons.photo_library_outlined,
                    variant: ActionButtonVariant.primary,
                    minHeight: AppTheme.primaryButtonHeight,
                    expand: true,
                    onPressed: () =>
                        _pickQrImage(context, ref, ImageSource.gallery),
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  LabeledActionButton(
                    label: strings.pickCameraButton,
                    icon: Icons.camera_alt_outlined,
                    variant: ActionButtonVariant.outlined,
                    minHeight: AppTheme.minTouchTarget,
                    expand: true,
                    onPressed: () =>
                        _pickQrImage(context, ref, ImageSource.camera),
                  ),
                  if (qrPath != null) ...[
                    const SizedBox(height: AppTheme.spacingSm),
                    LabeledActionButton(
                      label: strings.removeGcashQrButton,
                      icon: Icons.delete_outline,
                      variant: ActionButtonVariant.danger,
                      minHeight: AppTheme.minTouchTarget,
                      expand: true,
                      onPressed: () {
                        ref.read(gcashQrPathProvider.notifier).setPath(null);
                        showAppFeedback(
                          context,
                          strings.gcashQrRemovedFeedback,
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
