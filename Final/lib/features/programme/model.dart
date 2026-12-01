import '../../core/errors.dart';
import '../catalogue/model.dart';

class Screening {
  const Screening(this.id, this.showId, this.showName, this.day, this.question);
  final String id, showName, day, question;
  final int showId;
  Screening withId(String id) => Screening(id, showId, showName, day, question);
  Show? resolve(Iterable<Show> catalogue) {
    for (final show in catalogue) {
      if (show.id == showId) return show;
    }
    return null;
  }

  factory Screening.fromJson(Object? data) {
    final row = object(data, 'screening');
    final id = row['id'];
    if (id is! String && id is! int) throw BadResponse('id');
    return Screening(
      id.toString(),
      requiredField<int>(row, 'showId'),
      requiredField<String>(row, 'showName'),
      requiredField<String>(row, 'day'),
      requiredField<String>(row, 'question'),
    );
  }
  Map<String, Object?> toJson() => {
    'showId': showId,
    'showName': showName,
    'day': day,
    'question': question,
  };
}

String? validateDay(String? input) {
  final value = input?.trim() ?? '';
  final parsed = DateTime.tryParse(value);
  if (parsed == null ||
      !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) ||
      parsed.toIso8601String().split('T').first != value)
    return 'Enter a valid date as YYYY-MM-DD.';
  return null;
}

String? validateQuestion(String? value) =>
    (value?.trim().length ?? 0) < 8 ? 'Use at least 8 characters.' : null;
