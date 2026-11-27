import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/diary_entry.dart';
class DiaryStorageService {
  static const String _storageKey = 'photo_diary_entries';
  Future<List<DiaryEntry>> getEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);
    if (data == null) {
      return [];
    }
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((item) {
      return DiaryEntry.fromJson(item);
    }).toList();
  }
  Future<void> saveEntry(DiaryEntry entry) async {
    final entries = await getEntries();
    entries.insert(0, entry);
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );
    await prefs.setString(_storageKey, data);
  }
  Future<void> deleteEntry(String id) async {
    final entries = await getEntries();
    entries.removeWhere((entry) => entry.id == id);
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );
    await prefs.setString(_storageKey, data);
  }
}
