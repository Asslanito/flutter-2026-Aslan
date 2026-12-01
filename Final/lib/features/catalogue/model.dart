import '../../core/errors.dart';

class Show {
  const Show(this.id, this.name, this.genres, {this.network, this.summary});
  final int id;
  final String name;
  final List<String> genres;
  final String? network, summary;
  factory Show.fromJson(Object? data) {
    final row = object(data, 'show');
    final values = requiredField<List<dynamic>>(row, 'genres');
    final genres = values
        .map((v) => v is String ? v : throw BadResponse('genres[]'))
        .toList();
    final channel = row['network'];
    final summary = row['summary'];
    if (summary != null && summary is! String) throw BadResponse('summary');
    return Show(
      requiredField<int>(row, 'id'),
      requiredField<String>(row, 'name'),
      genres,
      network: channel == null
          ? null
          : requiredField<String>(object(channel, 'network'), 'name'),
      summary: summary as String?,
    );
  }
  String get description =>
      summary
          ?.replaceAll(RegExp('<[^>]+>'), '')
          .replaceAll('&amp;', '&')
          .replaceAll('&quot;', '"') ??
      'No synopsis available.';
  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'genres': genres,
    'network': network == null ? null : {'name': network},
    'summary': summary,
  };
}

class Results {
  const Results(this.shows, this.query, {this.cachedAt});
  final List<Show> shows;
  final String query;
  final DateTime? cachedAt;
}

String cacheAge(DateTime saved, DateTime now) {
  final age = now.difference(saved);
  if (age.inMinutes < 1) return 'less than a minute';
  if (age.inHours < 1) return '${age.inMinutes} min';
  if (age.inDays < 1) return '${age.inHours} h';
  return '${age.inDays} d';
}
