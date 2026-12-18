import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';

class HttpUserRepository implements UserRepository {
  HttpUserRepository.live(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow; // honest Offline, not an empty list
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    final r = await _api.get('/users');
    return _parse('users', r, (body) {
      if (body is! List) throw const FormatException('expected a JSON list');
      return [for (final e in body) _user(e)];
    });
  }

  @override
  Future<User> getById(int id) async {
    final r = await _api.get('/users/$id');
    return _parse('users/$id', r, (body) {
      return _user(body);
    });
  }

  @override
  Future<User> create(User draft) async {
    final r = await _api.post('/users', draft.toJson());
    if (r.statusCode != 201) {
      throw BadResponseException('users: expected 201, got ${r.statusCode}');
    }
    return _parse('users', r, (body) {
      return _user(body);
    });
  }

  User _user(dynamic value) {
    if (value case {'address': {'geo': {'lat': final lat}}}
        when lat is! String) {
      throw const BadResponseException('users: lat is not a String');
    }
    return User.fromJson(value as Map<String, dynamic>);
  }

  T _parse<T>(String where, http.Response r, T Function(dynamic) build) {
    final body = _api.decode(r);
    try {
      return build(body);
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$where: $e');
    }
  }
}
