import 'api_exception.dart';

typedef Json = Map<String, dynamic>;
T field<T>(Json data, String key, String resource) {
  final value = data[key];
  if (value is T) return value;
  throw BadResponseException('$resource: $key must be $T');
}

Json object(dynamic value, String name) {
  if (value is Json) return value;
  throw BadResponseException('$name: expected an object');
}

List<dynamic> array(dynamic value, String name) {
  if (value is List) return value;
  throw BadResponseException('$name: expected a list');
}
