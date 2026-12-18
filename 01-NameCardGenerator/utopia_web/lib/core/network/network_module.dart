import '../config/app_config.dart';
import 'api_client.dart';

class NetworkModule {
  NetworkModule({AppConfig? config})
      : config = config ?? AppConfig.fromEnvironment();

  final AppConfig config;

  late final ApiClient apiClient = ApiClient(config: config);

  void dispose() => apiClient.close();
}
