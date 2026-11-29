import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/json_fields.dart';
import 'country.dart';

class CountryCache {
  Future<File> _file() async =>
      File('${(await getApplicationDocumentsDirectory()).path}/countries.json');
  Future<void> save(String query, List<Country> countries) async {
    try {
      await (await _file()).writeAsString(
        jsonEncode({
          'q': query,
          'items': [for (final c in countries) c.toJson()],
        }),
        flush: true,
      );
    } on FileSystemException catch (e) {
      log(e.message, name: 'cache');
    }
  }

  Future<List<Country>?> read(String query) async {
    try {
      final f = await _file();
      if (!await f.exists()) return null;
      final j = object(jsonDecode(await f.readAsString()), 'cache');
      if (j['q'] != query) return null;
      return [
        for (final item in array(j['items'], 'cache'))
          Country.fromJson(object(item, 'country')),
      ];
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on BadResponseException {
      return null;
    }
  }
}
