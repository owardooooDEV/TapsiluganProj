import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Uploads picked meal photos and GCash QR images to the public `meal-photos`
/// Supabase Storage bucket, and persists `gcash_qr_path` in `app_settings`.
///
/// Falls back cleanly to local file paths when Supabase is not initialized
/// (for example in offline unit/widget tests).
class SupabaseStorageService {
  SupabaseStorageService._();

  static const String bucket = 'meal-photos';
  static const String gcashQrSettingKey = 'gcash_qr_path';

  static SupabaseClient? _clientOrNull() {
    try {
      final client = Supabase.instance.client;
      if (client.auth.currentSession == null) return null;
      return client;
    } catch (_) {
      return null;
    }
  }

  /// Uploads [file] to `meal-photos/<folder>/<timestamp>.jpg` and returns its
  /// public URL. Falls back to [file.path] if offline / not signed in.
  static Future<String> uploadImage(
    XFile file, {
    required String folder,
  }) async {
    final client = _clientOrNull();
    if (client == null) return file.path;

    try {
      final bytes = await file.readAsBytes();
      final objectPath = '$folder/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await client.storage.from(bucket).uploadBinary(
            objectPath,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );
      return client.storage.from(bucket).getPublicUrl(objectPath);
    } catch (_) {
      return file.path;
    }
  }

  static Future<String?> loadGcashQrUrl() async {
    final client = _clientOrNull();
    if (client == null) return null;
    try {
      final row = await client
          .from('app_settings')
          .select('value')
          .eq('key', gcashQrSettingKey)
          .maybeSingle();
      return row?['value'] as String?;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveGcashQrUrl(String? url) async {
    final client = _clientOrNull();
    if (client == null) return;
    try {
      await client.from('app_settings').upsert({
        'key': gcashQrSettingKey,
        'value': url,
      });
    } catch (_) {
      // Non-fatal; UI already updated.
    }
  }
}
