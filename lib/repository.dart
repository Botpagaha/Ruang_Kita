import 'package:supabase_flutter/supabase_flutter.dart';

import 'date_utils.dart';
import 'models.dart';

/// Semua akses ke Supabase lewat sini.
class Repository {
  SupabaseClient get _db => Supabase.instance.client;

  Future<Map<String, String>> fetchSettings() async {
    final rows = await _db.from('settings').select();
    return {for (final r in rows) r['key'] as String: r['value'] as String};
  }

  Future<void> setSetting(String key, String value) async {
    await _db.from('settings').upsert({'key': key, 'value': value});
  }

  Future<List<ImportantDate>> fetchImportantDates() async {
    final rows = await _db.from('important_dates').select().order('date');
    return rows.map(ImportantDate.fromMap).toList();
  }

  Future<void> insertImportantDate(ImportantDate d) async {
    await _db.from('important_dates').insert(d.toMap());
  }

  Future<void> updateImportantDate(ImportantDate d) async {
    await _db.from('important_dates').update(d.toMap()).eq('id', d.id!);
  }

  Future<void> deleteImportantDate(String id) async {
    await _db.from('important_dates').delete().eq('id', id);
  }

  Future<void> saveStartDate(DateTime d) =>
      setSetting('relationship_start_date', toIsoDate(d));
}
