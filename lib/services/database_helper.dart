import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/match_models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static sqflite.Database? _database;
  static const String _prefActiveMatchKey = 'offline_active_match';
  static const String _prefMatchesListKey = 'offline_matches_list';

  DatabaseHelper._init();

  Future<sqflite.Database?> get database async {
    if (kIsWeb) return null; // SQLite is native, fallback to shared_preferences on Web
    if (_database != null) return _database;
    try {
      final dbPath = await sqflite.getDatabasesPath();
      final path = p.join(dbPath, 'gully_cricket.db');
      _database = await sqflite.openDatabase(
        path,
        version: 1,
        onCreate: _createDB,
      );
      return _database;
    } catch (_) {
      return null;
    }
  }

  Future<void> _createDB(sqflite.Database db, int version) async {
    await db.execute('''
      CREATE TABLE matches_table (
        id INTEGER PRIMARY KEY,
        title TEXT,
        status TEXT,
        data TEXT,
        updated_at TEXT
      )
    ''');
  }

  Future<void> saveMatch(MatchModel match) async {
    final matchJsonStr = jsonEncode(match.toJson());

    // 1. SharedPreferences backup
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefActiveMatchKey, matchJsonStr);

      final existingListStr = prefs.getString(_prefMatchesListKey);
      List<dynamic> list = existingListStr != null ? jsonDecode(existingListStr) : [];
      list.removeWhere((item) => item['id'] == match.id);
      list.insert(0, match.toJson());
      await prefs.setString(_prefMatchesListKey, jsonEncode(list));
    } catch (e) {
      debugPrint('Error saving to SharedPreferences: $e');
    }

    // 2. SQLite Database save
    try {
      final db = await database;
      if (db != null) {
        await db.insert(
          'matches_table',
          {
            'id': match.id,
            'title': match.title,
            'status': match.status,
            'data': matchJsonStr,
            'updated_at': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
        );
      }
    } catch (e) {
      debugPrint('Error saving to SQLite database: $e');
    }
  }

  Future<MatchModel?> getActiveMatch() async {
    // Try SQLite first
    try {
      final db = await database;
      if (db != null) {
        final results = await db.query(
          'matches_table',
          orderBy: 'updated_at DESC',
          limit: 1,
        );
        if (results.isNotEmpty) {
          final dataStr = results.first['data'] as String;
          return MatchModel.fromJson(jsonDecode(dataStr));
        }
      }
    } catch (e) {
      debugPrint('Error fetching active match from SQLite: $e');
    }

    // Fallback to SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedStr = prefs.getString(_prefActiveMatchKey);
      if (cachedStr != null) {
        return MatchModel.fromJson(jsonDecode(cachedStr));
      }
    } catch (e) {
      debugPrint('Error fetching active match from SharedPreferences: $e');
    }

    return null;
  }

  Future<List<MatchModel>> getAllMatches() async {
    List<MatchModel> matches = [];

    // SQLite
    try {
      final db = await database;
      if (db != null) {
        final results = await db.query('matches_table', orderBy: 'updated_at DESC');
        for (var row in results) {
          final dataStr = row['data'] as String;
          matches.add(MatchModel.fromJson(jsonDecode(dataStr)));
        }
        if (matches.isNotEmpty) return matches;
      }
    } catch (e) {
      debugPrint('Error fetching all matches from SQLite: $e');
    }

    // SharedPreferences fallback
    try {
      final prefs = await SharedPreferences.getInstance();
      final listStr = prefs.getString(_prefMatchesListKey);
      if (listStr != null) {
        final List list = jsonDecode(listStr);
        return list.map((m) => MatchModel.fromJson(m)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching all matches from SharedPreferences: $e');
    }

    return matches;
  }

  Future<void> deleteMatch(int? id) async {
    if (id == null) return;

    try {
      final db = await database;
      if (db != null) {
        await db.delete('matches_table', where: 'id = ?', whereArgs: [id]);
      }
    } catch (e) {
      debugPrint('Error deleting from SQLite: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final activeStr = prefs.getString(_prefActiveMatchKey);
      if (activeStr != null) {
        final activeObj = jsonDecode(activeStr);
        if (activeObj['id'] == id) {
          await prefs.remove(_prefActiveMatchKey);
        }
      }

      final listStr = prefs.getString(_prefMatchesListKey);
      if (listStr != null) {
        List<dynamic> list = jsonDecode(listStr);
        list.removeWhere((item) => item['id'] == id);
        await prefs.setString(_prefMatchesListKey, jsonEncode(list));
      }
    } catch (e) {
      debugPrint('Error deleting from SharedPreferences: $e');
    }
  }

  Future<void> clearAll() async {
    try {
      final db = await database;
      if (db != null) {
        await db.delete('matches_table');
      }
    } catch (e) {
      debugPrint('Error clearing SQLite: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefActiveMatchKey);
      await prefs.remove(_prefMatchesListKey);
    } catch (e) {
      debugPrint('Error clearing SharedPreferences: $e');
    }
  }
}
