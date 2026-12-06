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

/// Teks bawaan di tabel settings (dari schema.sql). Selama pesan pembuka
/// masih berawalan ini, layar pembuka tidak ditampilkan otomatis.
const welcomePlaceholderPrefix = 'Isi pesan pembukamu';

bool isRealWelcomeMessage(String? m) =>
    m != null && m.trim().isNotEmpty && !m.trim().startsWith(welcomePlaceholderPrefix);

/// Kategori bucket list: kunci di database -> label di layar.
const bucketCategoryLabels = <String, String>{
  'tempat': 'Tempat',
  'makanan': 'Makanan',
  'film': 'Film',
  'lainnya': 'Lainnya',
};

String? _nullIfBlank(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();

/// Satu rencana di bucket list.
class BucketItem {
  const BucketItem({
    this.id,
    required this.title,
    this.category = 'lainnya',
    this.notes,
    this.done = false,
    this.completedAt,
    this.memoryNote,
  });

  final String? id;
  final String title;
  final String category;
  final String? notes;
  final bool done;
  final DateTime? completedAt;
  final String? memoryNote;

  factory BucketItem.fromMap(Map<String, dynamic> m) {
    final category = m['category'] as String?;
    final completed = m['completed_at'] as String?;
    return BucketItem(
      id: m['id'] as String,
      title: m['title'] as String,
      category: bucketCategoryLabels.containsKey(category) ? category! : 'lainnya',
      notes: m['notes'] as String?,
      done: m['status'] == 'terlaksana',
      completedAt: completed == null ? null : parseIsoDate(completed),
      memoryNote: m['memory_note'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'notes': _nullIfBlank(notes),
        'status': done ? 'terlaksana' : 'belum',
        'completed_at': done && completedAt != null ? toIsoDate(completedAt!) : null,
        'memory_note': _nullIfBlank(memoryNote),
      };

  /// Salinan dengan status baru. Menandai terlaksana mempertahankan tanggal
  /// yang sudah ada (atau memakai [today]); membatalkan menghapus tanggalnya.
  BucketItem withDone(bool value, DateTime today) => BucketItem(
        id: id,
        title: title,
        category: category,
        notes: notes,
        done: value,
        completedAt: value ? (completedAt ?? today) : null,
        memoryNote: memoryNote,
      );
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
