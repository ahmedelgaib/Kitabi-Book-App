import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/ai_service.dart';
import '../services/books_service.dart';
import '../services/storage_service.dart';

/// Overridden in `main.dart` after `SharedPreferences.getInstance()`.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// Provides the local storage wrapper backed by [SharedPreferences].
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(sharedPreferencesProvider));
});

/// Provides the Open Library API service powered by Dio.
final booksServiceProvider = Provider<BooksService>((ref) {
  return BooksService();
});

/// Provides the AI assistant service powered by Dio.
final aiServiceProvider = Provider<AiService>((ref) {
  return AiService();
});
