import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'errors.dart';

class ApiClient {
  ApiClient(this.httpClient, this.base, this.onUnauthorized, {this.token});
  final http.Client httpClient;
  final String base;
  final Future<void> Function() onUnauthorized;
  final String? Function()? token;

  Future<Object?> request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    final uri = Uri.parse('$base/$path').replace(queryParameters: query);
    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    final credential = token?.call();
    if (credential != null)
      request.headers['Authorization'] = 'Bearer $credential';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    try {
      final result = await httpClient
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
      final status = result.statusCode;
      if (status == 401) {
        await onUnauthorized();
        throw const Unauthorized401();
      }
      if (status == 404) throw const NotFound404();
      if (status >= 500 && status < 600) throw Server5xx(status);
      if (status < 200 || status >= 300) throw BadResponse('http.$status');
      if (result.bodyBytes.isEmpty) return null;
      return jsonDecode(utf8.decode(result.bodyBytes));
    } on FormatException {
      throw BadResponse('json');
    } on TimeoutException {
      throw const NoConnection();
    } on SocketException {
      throw const NoConnection();
    } on HandshakeException {
      throw const NoConnection();
    } on http.ClientException {
      throw const NoConnection();
    }
  }
}
