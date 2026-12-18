import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    required this.config,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final AppConfig config;
  final http.Client _httpClient;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
  }) {
    final uri = config.resolve(path).replace(
      queryParameters: queryParameters,
    );
    return _send(
      () => _httpClient.get(uri, headers: _headers(headers)),
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) {
    return _send(
      () => _httpClient.post(
        config.resolve(path),
        headers: _headers(headers),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) {
    return _send(
      () => _httpClient.put(
        config.resolve(path),
        headers: _headers(headers),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) {
    return _send(
      () => _httpClient.patch(
        config.resolve(path),
        headers: _headers(headers),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, String>? headers,
  }) {
    return _send(
      () => _httpClient.delete(
        config.resolve(path),
        headers: _headers(headers),
      ),
    );
  }

  Map<String, String> _headers(Map<String, String>? extra) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        ...?extra,
      };

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    late final http.Response response;

    try {
      response = await request().timeout(config.requestTimeout);
    } on TimeoutException {
      throw const ApiException(
        kind: ApiExceptionKind.timeout,
        message: 'Request timed out.',
      );
    } on http.ClientException {
      throw const ApiException(
        kind: ApiExceptionKind.network,
        message: 'Unable to connect to the server.',
      );
    } catch (error) {
      if (error is ApiException) rethrow;
      throw const ApiException(
        kind: ApiExceptionKind.unexpected,
        message: 'An unexpected communication error occurred.',
      );
    }

    final decoded = _decodeBody(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _mapHttpError(response.statusCode, decoded);
    }

    if (response.body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    if (decoded is Map<String, dynamic>) return decoded;

    throw const ApiException(
      kind: ApiExceptionKind.unexpected,
      message: 'The server returned an unsupported response format.',
    );
  }

  Object? _decodeBody(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  ApiException _mapHttpError(int status, Object? body) {
    String? code;
    String? message;

    if (body is Map<String, dynamic>) {
      code = body['code']?.toString();
      message = body['message']?.toString() ??
          body['error']?.toString();
    }

    final kind = switch (status) {
      400 => ApiExceptionKind.badRequest,
      401 => ApiExceptionKind.unauthorized,
      403 => ApiExceptionKind.forbidden,
      404 => ApiExceptionKind.notFound,
      409 => ApiExceptionKind.conflict,
      422 => ApiExceptionKind.validation,
      >= 500 => ApiExceptionKind.server,
      _ => ApiExceptionKind.unexpected,
    };

    return ApiException(
      kind: kind,
      statusCode: status,
      code: code,
      message: message ?? 'The request failed (HTTP $status).',
    );
  }

  void close() => _httpClient.close();
}
