// Defines typed network error categories shared by the API client and presentation layer.
enum ApiExceptionKind {
  network,
  timeout,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  server,
  unexpected,
}

class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.code,
  });

  final ApiExceptionKind kind;
  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => 'ApiException($kind, status: $statusCode, code: $code)';
}
