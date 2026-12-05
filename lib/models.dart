import 'date_utils.dart';

class ImportantDate {
  const ImportantDate({
    this.id,
    required this.title,
    required this.date,
    required this.repeatsYearly,
  });

  final String? id;
  final String title;
  final DateTime date;
  final bool repeatsYearly;

  factory ImportantDate.fromMap(Map<String, dynamic> m) => ImportantDate(
        id: m['id'] as String,
        title: m['title'] as String,
        date: parseIsoDate(m['date'] as String),
        repeatsYearly: m['repeats_yearly'] as bool,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'date': toIsoDate(date),
        'repeats_yearly': repeatsYearly,
      };
}

/// Satu tanggal penting beserta kemunculan terdekatnya.
class UpcomingDate {
  const UpcomingDate({
    required this.item,
    required this.occurrence,
    required this.daysLeft,
    required this.ordinal,
  });

  final ImportantDate item;
  final DateTime occurrence;
  final int daysLeft;

  /// "ke-N" untuk tanggal yang berulang tiap tahun (hari jadian ke-2, ulang tahun ke-21).
  final int? ordinal;

  factory UpcomingDate.from(ImportantDate item, DateTime today) {
    final t = dateOnly(today);
    final occ = nextOccurrence(item.date, t, repeatsYearly: item.repeatsYearly);
    final n = occ.year - item.date.year;
    return UpcomingDate(
      item: item,
      occurrence: occ,
      daysLeft: daysBetween(t, occ),
      ordinal: item.repeatsYearly && n > 0 ? n : null,
    );
  }
}
