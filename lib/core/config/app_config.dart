/// Runtime configuration, supplied with --dart-define at build/run time.
///
/// Example:
///   flutter run --dart-define=SUPABASE_URL=https://xyz.supabase.co \
///               --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
///
/// When Supabase values are absent the app runs in an explicit mock/demo
/// mode with local seed data. It never pretends a backend is connected.
abstract final class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Deep link used for Google OAuth return on Android/iOS.
  static const authRedirectUrl = 'shop13://login-callback';

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  /// Mock mode is the default until real credentials are provided.
  static bool get mockMode => !hasSupabase;

  static const storeName = 'Manjit Collections';
  static const storeTagline = 'Wear the everyday, beautifully.';
  static const currencySymbol = '₹';
}
