class AppStrings {
  static const String appName = 'AquaPure';
  static const String tagline = 'Pure Water. Pure Life.';
  static const String onboardingKey = 'has_seen_onboarding';
  static const String cartStorageKey = 'aquapure_cart_items';
  static const String themeModeKey = 'aquapure_theme_mode';

  static const String razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: '',
  );

  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );
}
