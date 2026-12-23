/// Supabase connection settings for the Tapsihan POS project.
///
/// Only the public URL and publishable key belong in the client app.
/// Never ship the `service_role` or secret key in Flutter code.
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://icaxlpzuezdyikwmgoab.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_RTULrzbnpJ1XSmEMYqKkpA_iPMzelo6',
  );
}
