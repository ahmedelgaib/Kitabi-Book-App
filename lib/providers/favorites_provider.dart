import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/book.dart';
import 'service_providers.dart';

/// Manages the user's favorite books and persists them locally.
class FavoritesNotifier extends Notifier<List<Book>> {
  @override
  List<Book> build() {
    return ref.read(storageServiceProvider).getFavorites();
  }

  bool isFavorite(String bookId) {
    return state.any((book) => book.id == bookId);
  }

  Future<void> toggleFavorite(Book book) async {
    final exists = isFavorite(book.id);
    final updated = exists
        ? state.where((item) => item.id != book.id).toList()
        : [book, ...state];

    state = updated;
    await ref.read(storageServiceProvider).saveFavorites(updated);
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, List<Book>>(
  FavoritesNotifier.new,
);
