// Owns the app-wide API configuration and client, and exposes the disposal point for the HTTP connection pool.
import '../config/app_config.dart';
import 'api_client.dart';

class NetworkModule {
  NetworkModule({AppConfig? config})
      : config = config ?? AppConfig.fromEnvironment();

  final AppConfig config;

  late final ApiClient apiClient = ApiClient(config: config);

  void dispose() => apiClient.close();
}
