import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';

/// Handles all local persistence using [SharedPreferences].
class StorageService {
  final SharedPreferences _prefs;

  const StorageService(this._prefs);

  static const String _keyLoggedIn = 'is_logged_in';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyArabic = 'is_arabic';
  static const String _keyLastSearch = 'last_search';
  static const String _keyFavorites = 'favorite_books';
  static const String _keyGeminiApiKey = 'gemini_api_key';
  static const String _notePrefix = 'book_note_';

  bool get isLoggedIn => _prefs.getBool(_keyLoggedIn) ?? false;
  String get userName => _prefs.getString(_keyUserName) ?? '';
  String get userEmail => _prefs.getString(_keyUserEmail) ?? '';

  Future<void> saveUserSession({
    required String name,
    required String email,
  }) async {
    await _prefs.setBool(_keyLoggedIn, true);
    await _prefs.setString(_keyUserName, name);
    await _prefs.setString(_keyUserEmail, email);
  }

  Future<void> clearUserSession() async {
    await _prefs.setBool(_keyLoggedIn, false);
    await _prefs.remove(_keyUserName);
    await _prefs.remove(_keyUserEmail);
  }

  bool get isDarkMode => _prefs.getBool(_keyDarkMode) ?? false;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_keyDarkMode, value);

  bool get isArabic => _prefs.getBool(_keyArabic) ?? false;
  Future<void> setArabic(bool value) => _prefs.setBool(_keyArabic, value);

  String get lastSearch => _prefs.getString(_keyLastSearch) ?? 'flutter';
  Future<void> setLastSearch(String query) =>
      _prefs.setString(_keyLastSearch, query);

  String get geminiApiKey => _prefs.getString(_keyGeminiApiKey) ?? '';
  Future<void> setGeminiApiKey(String key) =>
      _prefs.setString(_keyGeminiApiKey, key.trim());

  List<Book> getFavorites() {
    final rawList = _prefs.getStringList(_keyFavorites) ?? [];
    return rawList
        .map((item) => Book.fromJson(jsonDecode(item) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveFavorites(List<Book> books) async {
    final encoded = books.map((book) => jsonEncode(book.toJson())).toList();
    await _prefs.setStringList(_keyFavorites, encoded);
  }

  String getBookNote(String bookId) =>
      _prefs.getString('$_notePrefix$bookId') ?? '';

  Future<void> saveBookNote(String bookId, String note) =>
      _prefs.setString('$_notePrefix$bookId', note.trim());
}
