import 'package:flutter/foundation.dart';

import 'date_utils.dart';
import 'models.dart';
import 'repository.dart';

/// Data bersama untuk beranda dan layar tanggal penting.
class AppData extends ChangeNotifier {
  AppData(this._repo);

  final Repository _repo;

  DateTime? startDate;
  List<ImportantDate> dates = [];
  List<BucketItem> bucketItems = [];

  /// Pesan pembuka dari tabel settings. [welcomeSeen] bernilai true sampai data
  /// selesai dimuat, supaya layar pembuka tidak muncul sebelum waktunya.
  String? welcomeMessage;
  bool welcomeSeen = true;

  bool loading = true;
  String? error;

  // Mencegah galat bila layar ditutup (misalnya keluar akun) saat data masih dimuat.
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final settings = await _repo.fetchSettings();
      final rows = await _repo.fetchImportantDates();
      final items = await _repo.fetchBucketItems();
      final raw = settings['relationship_start_date'];
      startDate = raw == null ? null : parseIsoDate(raw);
      dates = rows;
      bucketItems = items;
      welcomeMessage = settings['welcome_message'];
      final uid = _repo.currentUserId;
      welcomeSeen = uid == null || settings.containsKey('welcome_seen:$uid');
    } catch (_) {
      error = 'Gagal memuat data. Periksa koneksi internet, lalu coba lagi.';
    }
    loading = false;
    notifyListeners();
  }

  /// Tanggal mendatang dulu (terdekat di atas), lalu yang sudah lewat.
  List<UpcomingDate> upcoming(DateTime today) {
    final all = [for (final d in dates) UpcomingDate.from(d, today)];
    final ahead = all.where((u) => u.daysLeft >= 0).toList()
      ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    final past = all.where((u) => u.daysLeft < 0).toList()
      ..sort((a, b) => b.daysLeft.compareTo(a.daysLeft));
    return [...ahead, ...past];
  }

  /// Item bucket list menurut status. Yang belum: terbaru dulu (urutan dari server).
  /// Yang terlaksana: tanggal terlaksana terbaru dulu.
  List<BucketItem> itemsWhere({required bool done}) {
    final list = bucketItems.where((i) => i.done == done).toList();
    if (done) {
      list.sort((a, b) {
        final da = a.completedAt, db = b.completedAt;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return db.compareTo(da);
      });
    }
    return list;
  }

  // Fungsi simpan melempar galat bila gagal; layar yang memanggil menampilkannya.

  Future<void> saveItem(BucketItem i) async {
    if (i.id == null) {
      await _repo.insertBucketItem(i);
    } else {
      await _repo.updateBucketItem(i);
    }
    await load();
  }

  Future<void> setItemDone(BucketItem i, bool done, DateTime today) async {
    await _repo.updateBucketItem(i.withDone(done, today));
    await load();
  }

  Future<void> deleteItem(String id) async {
    await _repo.deleteBucketItem(id);
    await load();
  }

  /// Menandai pesan pembuka sudah dibaca oleh akun yang sedang masuk.
  Future<void> markWelcomeSeen() async {
    final uid = _repo.currentUserId;
    if (uid == null) return;
    await _repo.setSetting('welcome_seen:$uid', '1');
    welcomeSeen = true;
    notifyListeners();
  }

  Future<void> saveStartDate(DateTime d) async {
    await _repo.saveStartDate(d);
    startDate = d;
    notifyListeners();
  }

  Future<void> saveDate(ImportantDate d) async {
    if (d.id == null) {
      await _repo.insertImportantDate(d);
    } else {
      await _repo.updateImportantDate(d);
    }
    await load();
  }

  Future<void> deleteDate(String id) async {
    await _repo.deleteImportantDate(id);
    await load();
  }
}
