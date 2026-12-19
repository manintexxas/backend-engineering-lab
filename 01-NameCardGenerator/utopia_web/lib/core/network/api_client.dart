// HTTP boundary for the Flutter app: builds requests, applies timeouts, decodes JSON, and maps transport or status failures to ApiException.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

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
  }) async {
    final uri = config.resolve(path);
    final requestUri = queryParameters == null
        ? uri
        : uri.replace(queryParameters: queryParameters);

    final value = await _send(
      () => _httpClient.get(requestUri, headers: _headers(headers)),
    );
    return _asMap(value);
  }


  Future<Map<String, dynamic>> uploadPhoto({
    required Uint8List bytes,
    required String filename,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      config.resolve('/storage/photos'),
    )
      ..headers['Accept'] = 'application/json'
      ..files.add(
        http.MultipartFile.fromBytes('photo', bytes, filename: filename),
      );

    final value = await _send(() async {
      final streamed = await _httpClient.send(request);
      return http.Response.fromStream(streamed);
    });
    return _asMap(value);
  }

  Future<List<dynamic>> getList(
    String path, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
  }) async {
    final uri = config.resolve(path);
    final requestUri = queryParameters == null
        ? uri
        : uri.replace(queryParameters: queryParameters);

    final value = await _send(
      () => _httpClient.get(requestUri, headers: _headers(headers)),
    );
    return _asList(value);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final value = await _send(
      () => _httpClient.post(
        config.resolve(path),
        headers: _headers(headers),
        body: body == null ? null : jsonEncode(body),
      ),
    );
    return _asMap(value);
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final value = await _send(
      () => _httpClient.put(
        config.resolve(path),
        headers: _headers(headers),
        body: body == null ? null : jsonEncode(body),
      ),
    );
    return _asMap(value);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final value = await _send(
      () => _httpClient.patch(
        config.resolve(path),
        headers: _headers(headers),
        body: body == null ? null : jsonEncode(body),
      ),
    );
    return _asMap(value);
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, String>? headers,
  }) async {
    final value = await _send(
      () => _httpClient.delete(
        config.resolve(path),
        headers: _headers(headers),
      ),
    );
    return _asMap(value);
  }

  Map<String, String> _headers(Map<String, String>? extra) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        ...?extra,
      };

  Future<Object?> _send(
    Future<http.Response> Function() request,
  ) async {
    late final http.Response response;

    try {
      response = await request().timeout(config.requestTimeout);
    } on TimeoutException {
      throw const ApiException(
        kind: ApiExceptionKind.timeout,
        message: 'The server took too long to respond.',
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

    final body = response.body.trim();
    Object? decoded;

    if (body.isNotEmpty) {
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        decoded = null;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _mapHttpError(response.statusCode, decoded);
    }

    if (body.isEmpty) return null;

    if (decoded == null) {
      throw const ApiException(
        kind: ApiExceptionKind.unexpected,
        message: 'The server returned an invalid JSON response.',
      );
    }

    return decoded;
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value == null) return <String, dynamic>{};
    if (value is Map<String, dynamic>) return value;

    throw const ApiException(
      kind: ApiExceptionKind.unexpected,
      message: 'The server response was not a JSON object.',
    );
  }

  List<dynamic> _asList(Object? value) {
    if (value == null) return <dynamic>[];
    if (value is List<dynamic>) return value;

    throw const ApiException(
      kind: ApiExceptionKind.unexpected,
      message: 'The server response was not a JSON list.',
    );
  }

  ApiException _mapHttpError(int status, Object? body) {
    String? code;
    String? message;

    if (body is Map<String, dynamic>) {
      code = body['code']?.toString();
      message = body['message']?.toString() ?? body['error']?.toString();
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
