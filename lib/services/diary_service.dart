import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/diary_entry.dart';

class DiaryService {
  final _supabase = Supabase.instance.client;
  final _bucket = 'diary-photos';
  final _table = 'diary_entries';

  // Upload via bytes (untuk web)
  Future<String> uploadPhotoBytes(Uint8List bytes, String ext) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _supabase.storage.from(_bucket).uploadBinary(fileName, bytes);
    return _supabase.storage.from(_bucket).getPublicUrl(fileName);
  }

  Future<void> addEntry({
    required String photoUrl,
    required String caption,
    required String mood,
  }) async {
    await _supabase.from(_table).insert({
      'photo_url': photoUrl,
      'caption': caption,
      'mood': mood,
    });
  }

  Future<List<DiaryEntry>> getEntries() async {
    final response = await _supabase
        .from(_table)
        .select()
        .order('created_at', ascending: false);
    return (response as List).map((json) => DiaryEntry.fromJson(json)).toList();
  }

  Future<List<DiaryEntry>> getEntriesByMood(String mood) async {
    final response = await _supabase
        .from(_table)
        .select()
        .eq('mood', mood)
        .order('created_at', ascending: false);
    return (response as List).map((json) => DiaryEntry.fromJson(json)).toList();
  }

  Future<List<DiaryEntry>> getEntriesByDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final response = await _supabase
        .from(_table)
        .select()
        .gte('created_at', start.toIso8601String())
        .lt('created_at', end.toIso8601String())
        .order('created_at', ascending: false);
    return (response as List).map((json) => DiaryEntry.fromJson(json)).toList();
  }

  Future<void> deleteEntry(String id) async {
    await _supabase.from(_table).delete().eq('id', id);
  }
}
