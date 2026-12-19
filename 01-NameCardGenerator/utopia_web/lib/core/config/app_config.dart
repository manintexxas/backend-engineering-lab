// Reads and validates build-time API configuration and resolves endpoint paths into complete request URLs.
class AppConfig {
  const AppConfig({
    required this.baseUrl,
    this.requestTimeout = const Duration(seconds: 15),
  });

  final String baseUrl;
  final Duration requestTimeout;

  factory AppConfig.fromEnvironment() {
    const rawBaseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://127.0.0.1:8080',
    );

    final normalized = rawBaseUrl.trim().replaceFirst(
      RegExp(r'/+$'),
      '',
    );

    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw const FormatException(
        'API_BASE_URL must be a valid HTTP or HTTPS URL.',
      );
    }

    return AppConfig(baseUrl: normalized);
  }

  Uri resolve(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalizedPath');
  }
}
