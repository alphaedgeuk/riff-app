/// Environment configuration
///
/// This class provides access to environment variables that are configured
/// at compile time using --dart-define flags.
class EnvConfig {
  /// Riff API base URL
  static const String riffApiUrl = String.fromEnvironment(
    'RIFF_API_URL',
    defaultValue: 'http://localhost:8080',
  );

  /// Ideal Postcodes API URL
  static const String idealPostcodesApiUrl = String.fromEnvironment(
    'IDEAL_POSTCODES_API_URL',
    defaultValue: 'https://api.ideal-postcodes.co.uk/v1',
  );

  /// Ideal Postcodes API Key
  static const String idealPostcodesApiKey = String.fromEnvironment(
    'IDEAL_POSTCODES_API_KEY',
    defaultValue: '',
  );
}
