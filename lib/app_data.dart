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
      final raw = settings['relationship_start_date'];
      startDate = raw == null ? null : parseIsoDate(raw);
      dates = rows;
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

  // Fungsi simpan melempar galat bila gagal; layar yang memanggil menampilkannya.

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
