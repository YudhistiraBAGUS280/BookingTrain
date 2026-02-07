import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

typedef AuthTokenProvider = Future<String?> Function();

typedef HeadersProvider = Future<Map<String, String>> Function();

class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
    this.defaultHeaders = const <String, String>{},
    this.authTokenProvider,
    this.extraHeadersProvider,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  final Duration timeout;
  final Map<String, String> defaultHeaders;
  final AuthTokenProvider? authTokenProvider;
  final HeadersProvider? extraHeadersProvider;

  Uri _uri(String path, [Map<String, dynamic>? queryParameters]) {
    var uri = Uri.parse(baseUrl);
    if (!uri.path.endsWith('/')) {
      uri = uri.replace(path: '${uri.path}/');
    }

    final resolved = uri.resolve(path.replaceFirst(RegExp(r'^/+'), ''));

    if (queryParameters == null || queryParameters.isEmpty) {
      return resolved;
    }

    final qp = <String, String>{};
    queryParameters.forEach((key, value) {
      if (value == null) {
        return;
      }
      qp[key] = value.toString();
    });

    return resolved.replace(
      queryParameters: <String, String>{
        ...resolved.queryParameters,
        ...qp,
      },
    );
  }

  Future<Map<String, String>> _buildHeaders({
    Map<String, String>? headers,
    bool json = true,
  }) async {
    final merged = <String, String>{
      ...defaultHeaders,
      ...?headers,
    };

    if (json) {
      merged.putIfAbsent('Accept', () => 'application/json');
      merged.putIfAbsent('Content-Type', () => 'application/json');
    }

    if (authTokenProvider != null) {
      final token = await authTokenProvider!();
      if (token != null && token.isNotEmpty) {
        merged['Authorization'] = 'Bearer $token';
      }
    }

    if (extraHeadersProvider != null) {
      final extra = await extraHeadersProvider!();
      merged.addAll(extra);
    }

    return merged;
  }

  Object? _decodeBody(http.Response response) {
    final text = response.body;
    if (text.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(text);
    } catch (_) {
      return text;
    }
  }

  void _ensureSuccess(http.Response response, Object? decodedBody) {
    final status = response.statusCode;
    if (status >= 200 && status < 300) {
      return;
    }

    String message;
    if (decodedBody is Map && decodedBody['message'] != null) {
      message = decodedBody['message'].toString();
    } else if (decodedBody is String && decodedBody.isNotEmpty) {
      message = decodedBody;
    } else {
      message = response.reasonPhrase ?? 'Request failed';
    }

    throw ApiException(
      message: message,
      statusCode: status,
      body: decodedBody,
    );
  }

  Future<T?> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _uri(path, queryParameters);
    final reqHeaders = await _buildHeaders(headers: headers);

    final response = await _client.get(uri, headers: reqHeaders).timeout(timeout);
    final decoded = _decodeBody(response);
    _ensureSuccess(response, decoded);

    return decoded as T?;
  }

  Future<T?> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _uri(path, queryParameters);
    final reqHeaders = await _buildHeaders(headers: headers);

    final response = await _client.delete(uri, headers: reqHeaders).timeout(timeout);
    final decoded = _decodeBody(response);
    _ensureSuccess(response, decoded);

    return decoded as T?;
  }

  Future<T?> post<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _uri(path, queryParameters);
    final reqHeaders = await _buildHeaders(headers: headers);

    final encoded = body == null ? null : jsonEncode(body);

    final response = await _client
        .post(uri, headers: reqHeaders, body: encoded)
        .timeout(timeout);

    final decoded = _decodeBody(response);
    _ensureSuccess(response, decoded);

    return decoded as T?;
  }

  Future<T?> put<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _uri(path, queryParameters);
    final reqHeaders = await _buildHeaders(headers: headers);

    final encoded = body == null ? null : jsonEncode(body);

    final response = await _client
        .put(uri, headers: reqHeaders, body: encoded)
        .timeout(timeout);

    final decoded = _decodeBody(response);
    _ensureSuccess(response, decoded);

    return decoded as T?;
  }

  Future<T?> patch<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _uri(path, queryParameters);
    final reqHeaders = await _buildHeaders(headers: headers);

    final encoded = body == null ? null : jsonEncode(body);

    final response = await _client
        .patch(uri, headers: reqHeaders, body: encoded)
        .timeout(timeout);

    final decoded = _decodeBody(response);
    _ensureSuccess(response, decoded);

    return decoded as T?;
  }

  void close() {
    _client.close();
  }
}
