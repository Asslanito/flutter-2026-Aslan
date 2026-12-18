import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {required this.host, this.store, this.local = false});
  factory ApiClient.live(
    String host, {
    SecureStore? store,
    bool local = false,
  }) => ApiClient(http.Client(), host: host, store: store, local: local);
  final http.Client _client;
  final String host;
  final SecureStore? store;
  final bool local;

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Set<int> expected = const {200},
  }) async {
    if (host.isEmpty) {
      throw const BadResponseException(
        'Set TRIPS_HOST to your HTTPS collection backend.',
      );
    }
    final uri = local && kDebugMode && host == '10.0.2.2:3000'
        ? Uri.http(host, path, query)
        : Uri.https(host, path, query);
    final req = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    final token = await store?.readToken();
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(body);
    }
    final watch = Stopwatch()..start();
    try {
      final response = await _send(req).timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        log(
          '$method ${uri.path} ${response.statusCode} ${watch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
      _check(response.statusCode, expected);
      if (method == 'DELETE') return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  Future<http.Response> _send(http.Request request) async =>
      http.Response.fromStream(await _client.send(request));
  void _check(int status, Set<int> expected) {
    if (expected.contains(status)) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    throw BadResponseException('Unexpected HTTP $status');
  }
}
