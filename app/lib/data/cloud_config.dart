// This is a public client key, never a service-role or secret key.
abstract final class CloudConfig {
  static const enabled = bool.fromEnvironment('MENTALCARE_CLOUD', defaultValue: false);
  static const url = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://bmlrqqcrxifqmrftgzof.supabase.co');
  static const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY', defaultValue: 'sb_publishable_6gZqrNuOANyZ2hcvIqaFog__WlP6F_F');
  static const emailRedirect = String.fromEnvironment('MC_CONFIRM_REDIRECT', defaultValue: 'https://lamberthrumpaidus.tech/mentalcare/');
}
