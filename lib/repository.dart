import 'package:supabase_flutter/supabase_flutter.dart';

import 'date_utils.dart';
import 'models.dart';

/// Semua akses ke Supabase lewat sini.
class Repository {
  SupabaseClient get _db => Supabase.instance.client;

  String? get currentUserId => _db.auth.currentUser?.id;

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

  Future<List<BucketItem>> fetchBucketItems() async {
    final rows = await _db.from('bucket_items').select().order('created_at', ascending: false);
    return rows.map(BucketItem.fromMap).toList();
  }

  Future<void> insertBucketItem(BucketItem i) async {
    await _db.from('bucket_items').insert(i.toMap());
  }

  Future<void> updateBucketItem(BucketItem i) async {
    await _db.from('bucket_items').update(i.toMap()).eq('id', i.id!);
  }

  Future<void> deleteBucketItem(String id) async {
    await _db.from('bucket_items').delete().eq('id', id);
  }

  Future<void> saveStartDate(DateTime d) =>
      setSetting('relationship_start_date', toIsoDate(d));
}
