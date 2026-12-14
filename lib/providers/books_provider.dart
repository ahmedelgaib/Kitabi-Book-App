import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/book.dart';
import '../services/books_service.dart';
import 'service_providers.dart';

/// State for the paginated books catalog.
class BooksState {
  final List<Book> books;
  final String query;
  final int currentPage;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final BooksApiException? error;
  final bool loadMoreFailed;

  const BooksState({
    this.books = const [],
    this.query = 'flutter',
    this.currentPage = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.loadMoreFailed = false,
  });

  BooksState copyWith({
    List<Book>? books,
    String? query,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    BooksApiException? error,
    bool clearError = false,
    bool? loadMoreFailed,
  }) {
    return BooksState(
      books: books ?? this.books,
      query: query ?? this.query,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}

/// Fetches, searches, refreshes, and paginates books via [BooksService].
class BooksNotifier extends Notifier<BooksState> {
  static const int _pageSize = 15;

  @override
  BooksState build() {
    final lastSearch = ref.read(storageServiceProvider).lastSearch;
    Future.microtask(() => fetchBooks(query: lastSearch));
    return BooksState(query: lastSearch, isLoading: true);
  }

  Future<void> fetchBooks({String? query}) async {
    final nextQuery = (query ?? state.query).trim().isEmpty
        ? 'flutter'
        : (query ?? state.query).trim();

    state = state.copyWith(
      query: nextQuery,
      isLoading: true,
      currentPage: 1,
      hasMore: true,
      clearError: true,
      loadMoreFailed: false,
    );

    await ref.read(storageServiceProvider).setLastSearch(nextQuery);

    try {
      final result = await ref.read(booksServiceProvider).searchBooks(
            query: nextQuery,
            page: 1,
            limit: _pageSize,
          );

      state = state.copyWith(
        books: result.books,
        isLoading: false,
        currentPage: 1,
        hasMore: result.books.length < result.totalFound &&
            result.books.length >= _pageSize,
        clearError: true,
      );
    } on BooksApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e,
      );
    }
  }

  /// Loads the next page when the user scrolls near the bottom of the list.
  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true, loadMoreFailed: false);
    final nextPage = state.currentPage + 1;

    try {
      final result = await ref.read(booksServiceProvider).searchBooks(
            query: state.query,
            page: nextPage,
            limit: _pageSize,
          );

      final combined = [...state.books, ...result.books];
      state = state.copyWith(
        books: combined,
        currentPage: nextPage,
        isLoadingMore: false,
        hasMore: combined.length < result.totalFound &&
            result.books.length >= _pageSize,
      );
    } on BooksApiException {
      state = state.copyWith(
        isLoadingMore: false,
        loadMoreFailed: true,
      );
    }
  }
}

final booksProvider = NotifierProvider<BooksNotifier, BooksState>(
  BooksNotifier.new,
);
