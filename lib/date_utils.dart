// Logika tanggal murni (tanpa Flutter dan Supabase) supaya mudah diuji.

const monthNames = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Membuang jam, menit, dan detik.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isLeapYear(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Selisih hari kalender (to dikurangi from). Memakai UTC agar tidak
/// terpengaruh pergantian jam musim panas.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(to.year, to.month, to.day)
    .difference(DateTime.utc(from.year, from.month, from.day))
    .inDays;

/// "10 Januari 2025"
String formatDate(DateTime d) => '${d.day} ${monthNames[d.month - 1]} ${d.year}';

/// "2025-01-10", format yang dipakai kolom date di Supabase.
String toIsoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseIsoDate(String s) {
  final p = s.substring(0, 10).split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

DateTime _addMonths(DateTime s, int n) {
  final index = s.month - 1 + n;
  final year = s.year + index ~/ 12;
  final month = index % 12 + 1;
  final day = s.day < daysInMonth(year, month) ? s.day : daysInMonth(year, month);
  return DateTime(year, month, day);
}

/// Lama waktu dari [start] sampai [today] dalam tahun, bulan, dan hari.
({int years, int months, int days}) elapsed(DateTime start, DateTime today) {
  final s = dateOnly(start);
  final t = dateOnly(today);
  if (t.isBefore(s)) return (years: 0, months: 0, days: 0);

  var totalMonths = (t.year - s.year) * 12 + t.month - s.month;
  if (_addMonths(s, totalMonths).isAfter(t)) totalMonths--;
  final days = daysBetween(_addMonths(s, totalMonths), t);
  return (years: totalMonths ~/ 12, months: totalMonths % 12, days: days);
}

/// "1 tahun 10 bulan 25 hari"; bagian yang nol dilewati.
String describeElapsed(({int years, int months, int days}) e) {
  final parts = <String>[
    if (e.years > 0) '${e.years} tahun',
    if (e.months > 0) '${e.months} bulan',
    if (e.days > 0) '${e.days} hari',
  ];
  return parts.isEmpty ? 'hari pertama' : parts.join(' ');
}

/// Tanggal [date] pada tahun [year]. 29 Februari jatuh ke 28 Februari
/// di tahun yang bukan kabisat.
DateTime occurrenceIn(DateTime date, int year) {
  if (date.month == 2 && date.day == 29 && !isLeapYear(year)) {
    return DateTime(year, 2, 28);
  }
  return DateTime(year, date.month, date.day);
}

/// Kemunculan berikutnya (hari ini dihitung). Untuk tanggal yang tidak
/// berulang, hasilnya tanggal itu sendiri (bisa sudah lewat).
DateTime nextOccurrence(DateTime date, DateTime today, {required bool repeatsYearly}) {
  final d = dateOnly(date);
  final t = dateOnly(today);
  if (!repeatsYearly) return d;
  var c = occurrenceIn(d, t.year);
  if (c.isBefore(t)) c = occurrenceIn(d, t.year + 1);
  return c;
}

/// "Hari ini!", "Besok", "12 hari lagi", atau "Sudah lewat".
String countdownLabel(int daysLeft) {
  if (daysLeft < 0) return 'Sudah lewat';
  if (daysLeft == 0) return 'Hari ini!';
  if (daysLeft == 1) return 'Besok';
  return '$daysLeft hari lagi';
}
