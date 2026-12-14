import 'package:books_app/models/book.dart';
import 'package:books_app/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('StorageService persists session, favorites, settings, and notes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);

    await storage.saveUserSession(name: 'Ahmed', email: 'ahmed@example.com');
    await storage.setDarkMode(true);
    await storage.setArabic(true);
    await storage.setLastSearch('dart');
    await storage.saveBookNote('/works/OL1W', 'Great chapter on widgets');
    await storage.saveFavorites(const [
      Book(id: '/works/OL1W', title: 'Dart Guide', authors: ['Author A']),
    ]);

    // Simulate reading from a fresh StorageService instance after app restart.
    final reopenedStorage = StorageService(prefs);
    expect(reopenedStorage.isLoggedIn, isTrue);
    expect(reopenedStorage.userName, 'Ahmed');
    expect(reopenedStorage.isDarkMode, isTrue);
    expect(reopenedStorage.isArabic, isTrue);
    expect(reopenedStorage.lastSearch, 'dart');
    expect(
      reopenedStorage.getBookNote('/works/OL1W'),
      'Great chapter on widgets',
    );
    expect(reopenedStorage.getFavorites().length, 1);
    expect(reopenedStorage.getFavorites().first.title, 'Dart Guide');
  });
}
