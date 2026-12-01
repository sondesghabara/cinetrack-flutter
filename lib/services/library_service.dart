import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/media.dart';

/// Incrémenté à chaque modification de la liste, pour rafraîchir les écrans.
final ValueNotifier<int> libraryChanged = ValueNotifier(0);

/// CRUD de la liste personnelle (À voir / En cours / Vu), séparée par utilisateur.
/// Plus tard, ce service appellera l'API REST /films (volet SOA).
class LibraryService {
  static String _k(String email) => 'library_$email';

  // Read
  static Future<List<SavedMedia>> list(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_k(email));
    if (raw == null) return [];
    final items = (jsonDecode(raw) as List)
        .map((e) => SavedMedia.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    items.sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return items;
  }

  static Future<void> _save(String email, List<SavedMedia> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _k(email), jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  static Future<SavedMedia?> find(String email, Media m) async {
    final items = await list(email);
    for (final s in items) {
      if (s.media.id == m.id && s.media.type == m.type) return s;
    }
    return null;
  }

  // Create + Update
  static Future<void> upsert(String email, SavedMedia item) async {
    final items = await list(email);
    final i = items.indexWhere((e) => e.key == item.key);
    if (i == -1) {
      items.add(item);
    } else {
      items[i] = item;
    }
    await _save(email, items);
  }

  // Delete
  static Future<void> delete(String email, String key) async {
    final items = await list(email);
    items.removeWhere((e) => e.key == key);
    await _save(email, items);
  }
}
