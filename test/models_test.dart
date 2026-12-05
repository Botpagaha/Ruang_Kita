import 'package:flutter_test/flutter_test.dart';
import 'package:ruang_kita/models.dart';

void main() {
  group('BucketItem.fromMap', () {
    test('item yang belum terlaksana', () {
      final i = BucketItem.fromMap({
        'id': '1',
        'title': 'Ke Bali',
        'category': 'tempat',
        'notes': null,
        'status': 'belum',
        'completed_at': null,
        'memory_note': null,
      });
      expect(i.done, false);
      expect(i.completedAt, isNull);
      expect(i.category, 'tempat');
    });

    test('item yang sudah terlaksana', () {
      final i = BucketItem.fromMap({
        'id': '2',
        'title': 'Makan sate',
        'category': 'makanan',
        'notes': 'warung dekat kampus',
        'status': 'terlaksana',
        'completed_at': '2026-12-05',
        'memory_note': 'Enak sekali',
      });
      expect(i.done, true);
      expect(i.completedAt, DateTime(2026, 12, 5));
      expect(i.memoryNote, 'Enak sekali');
    });

    test('kategori tidak dikenal jatuh ke lainnya', () {
      final i = BucketItem.fromMap({
        'id': '3',
        'title': 'x',
        'category': 'aneh',
        'status': 'belum',
      });
      expect(i.category, 'lainnya');
    });
  });

  group('BucketItem.toMap', () {
    test('catatan kosong menjadi null', () {
      final m = const BucketItem(title: 'Ke Bali', notes: '   ', memoryNote: '').toMap();
      expect(m['notes'], isNull);
      expect(m['memory_note'], isNull);
      expect(m['status'], 'belum');
    });

    test('belum terlaksana tidak menyimpan tanggal terlaksana', () {
      final m = BucketItem(title: 'x', done: false, completedAt: DateTime(2026, 12, 5)).toMap();
      expect(m['completed_at'], isNull);
    });

    test('terlaksana menyimpan tanggal dalam format ISO', () {
      final m = BucketItem(title: 'x', done: true, completedAt: DateTime(2026, 1, 5)).toMap();
      expect(m['status'], 'terlaksana');
      expect(m['completed_at'], '2026-01-05');
    });
  });

  group('BucketItem.withDone', () {
    final today = DateTime(2026, 12, 5);

    test('menandai terlaksana memakai hari ini bila belum ada tanggal', () {
      expect(const BucketItem(title: 'x').withDone(true, today).completedAt, today);
    });

    test('menandai terlaksana mempertahankan tanggal yang sudah ada', () {
      final i = BucketItem(title: 'x', completedAt: DateTime(2026, 6, 1));
      expect(i.withDone(true, today).completedAt, DateTime(2026, 6, 1));
    });

    test('membatalkan menghapus tanggal', () {
      final i = BucketItem(title: 'x', done: true, completedAt: DateTime(2026, 6, 1));
      final undone = i.withDone(false, today);
      expect(undone.done, false);
      expect(undone.completedAt, isNull);
    });
  });
}
