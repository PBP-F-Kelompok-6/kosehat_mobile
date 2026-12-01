/// Shared backend configuration for every KoSehat module.
///
/// The default points at the deployed Django app on PWS. To run against a
/// local Django server, pass a different base URL at build time, e.g.
///
///   flutter run --dart-define=KOSEHAT_BASE_URL=http://10.0.2.2:8000   (Android emulator)
///   flutter run -d chrome --dart-define=KOSEHAT_BASE_URL=http://localhost:8000
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'KOSEHAT_BASE_URL',
    defaultValue: 'https://dzakwan-farabi-kosehat.pws.cs.ui.ac.id',
  );

  /// Builds a full URL from a backend path such as `/recipe/api/recipes/`.
  static String url(String path) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final suffix = path.startsWith('/') ? path : '/$path';
    return '$base$suffix';
  }
}
