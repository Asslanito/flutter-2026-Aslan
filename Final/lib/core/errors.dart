import 'dart:developer' as dev;

sealed class ApiException implements Exception {
  const ApiException();
}

final class NoConnection extends ApiException {
  const NoConnection();
}

final class Unauthorized401 extends ApiException {
  const Unauthorized401();
}

final class NotFound404 extends ApiException {
  const NotFound404();
}

final class Server5xx extends ApiException {
  final int status;
  const Server5xx(this.status);
}

final class BadResponse extends ApiException {
  final String field;
  BadResponse(this.field) {
    dev.log('Invalid or unavailable field: $field', name: 'screen_club');
  }
}

String message(ApiException error) => switch (error) {
  NoConnection() => 'Offline. Check your connection and retry.',
  Unauthorized401() => 'Session expired. Sign in again.',
  NotFound404() => 'This item is gone. Go back.',
  Server5xx(:final status) => 'Server error ($status). Please retry.',
  BadResponse() => 'Something went wrong. Please retry.',
};
Map<String, dynamic> object(Object? value, String field) =>
    value is Map<String, dynamic> ? value : throw BadResponse(field);
T requiredField<T>(Map<String, dynamic> item, String field) {
  final value = item[field];
  return value is T ? value : throw BadResponse(field);
}
