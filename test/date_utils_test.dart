import 'package:flutter_test/flutter_test.dart';
import 'package:ruang_kita/date_utils.dart';

void main() {
  group('daysBetween', () {
    test('satu hari', () {
      expect(daysBetween(DateTime(2025, 1, 10), DateTime(2025, 1, 11)), 1);
    });
    test('hari yang sama', () {
      expect(daysBetween(DateTime(2026, 12, 5), DateTime(2026, 12, 5)), 0);
    });
    test('satu tahun biasa', () {
      expect(daysBetween(DateTime(2025, 1, 10), DateTime(2026, 1, 10)), 365);
    });
  });

  group('elapsed', () {
    test('10 Jan 2025 sampai 5 Des 2026', () {
      final e = elapsed(DateTime(2025, 1, 10), DateTime(2026, 12, 5));
      expect((e.years, e.months, e.days), (1, 10, 25));
    });
    test('tepat satu tahun', () {
      final e = elapsed(DateTime(2025, 1, 10), DateTime(2026, 1, 10));
      expect((e.years, e.months, e.days), (1, 0, 0));
    });
    test('akhir bulan: 31 Jan sampai 1 Mar', () {
      final e = elapsed(DateTime(2025, 1, 31), DateTime(2025, 3, 1));
      expect((e.years, e.months, e.days), (0, 1, 1));
    });
    test('tanggal mulai di masa depan', () {
      final e = elapsed(DateTime(2030, 1, 1), DateTime(2026, 12, 5));
      expect((e.years, e.months, e.days), (0, 0, 0));
    });
    test('describeElapsed melewati bagian nol', () {
      expect(describeElapsed((years: 1, months: 0, days: 3)), '1 tahun 3 hari');
      expect(describeElapsed((years: 0, months: 0, days: 0)), 'hari pertama');
    });
  });

  group('nextOccurrence', () {
    test('ulang tahun belum lewat tahun ini', () {
      final n = nextOccurrence(DateTime(2006, 9, 17), DateTime(2026, 8, 1), repeatsYearly: true);
      expect(n, DateTime(2026, 9, 17));
    });
    test('ulang tahun sudah lewat, pindah ke tahun depan', () {
      final n = nextOccurrence(DateTime(2006, 8, 24), DateTime(2026, 12, 5), repeatsYearly: true);
      expect(n, DateTime(2027, 8, 24));
    });
    test('hari H sama dengan hari ini', () {
      final n = nextOccurrence(DateTime(2006, 8, 24), DateTime(2026, 8, 24), repeatsYearly: true);
      expect(n, DateTime(2026, 8, 24));
    });
    test('hari jadian berikutnya', () {
      final n = nextOccurrence(DateTime(2025, 1, 10), DateTime(2026, 12, 5), repeatsYearly: true);
      expect(n, DateTime(2027, 1, 10));
      expect(daysBetween(DateTime(2026, 12, 5), n), 36);
    });
    test('29 Februari jatuh ke 28 Februari di tahun biasa', () {
      final n = nextOccurrence(DateTime(2004, 2, 29), DateTime(2026, 12, 5), repeatsYearly: true);
      expect(n, DateTime(2027, 2, 28));
    });
    test('tanggal tidak berulang tetap tanggalnya', () {
      final n = nextOccurrence(DateTime(2025, 6, 1), DateTime(2026, 12, 5), repeatsYearly: false);
      expect(n, DateTime(2025, 6, 1));
    });
  });

  group('format', () {
    test('formatDate', () => expect(formatDate(DateTime(2025, 1, 10)), '10 Januari 2025'));
    test('toIsoDate dan parseIsoDate', () {
      expect(toIsoDate(DateTime(2025, 1, 5)), '2025-01-05');
      expect(parseIsoDate('2025-01-05'), DateTime(2025, 1, 5));
    });
    test('countdownLabel', () {
      expect(countdownLabel(0), 'Hari ini!');
      expect(countdownLabel(1), 'Besok');
      expect(countdownLabel(36), '36 hari lagi');
      expect(countdownLabel(-3), 'Sudah lewat');
    });
  });
}
