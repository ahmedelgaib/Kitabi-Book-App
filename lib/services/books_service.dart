import 'package:dio/dio.dart';

import '../models/book.dart';

/// Categories of network errors so the UI can show clear messages.
enum ApiErrorType { noInternet, timeout, server, unknown }

/// Custom exception thrown by API services after catching [DioException].
class BooksApiException implements Exception {
  final ApiErrorType type;
  final int? statusCode;

  const BooksApiException({required this.type, this.statusCode});
}

/// Paginated response wrapper returned by [BooksService.searchBooks].
class BooksPageResult {
  final List<Book> books;
  final int totalFound;

  const BooksPageResult({required this.books, required this.totalFound});
}

/// Fetches book data from the public Open Library REST API using [Dio].
class BooksService {
  final Dio _dio;

  BooksService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://openlibrary.org',
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 12),
              ),
            );

  /// Searches books with pagination support (`page` starts at 1).
  Future<BooksPageResult> searchBooks({
    required String query,
    int page = 1,
    int limit = 15,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/search.json',
        queryParameters: {
          'q': query.trim().isEmpty ? 'flutter' : query.trim(),
          'page': page,
          'limit': limit,
          'fields':
              'key,title,author_name,first_publish_year,cover_i,edition_count,number_of_pages_median,subject',
        },
      );

      final data = response.data ?? {};
      final docs = (data['docs'] as List<dynamic>?) ?? [];
      final totalFound = (data['numFound'] as int?) ?? docs.length;

      final books = docs
          .whereType<Map<String, dynamic>>()
          .map(Book.fromJson)
          .toList();

      return BooksPageResult(books: books, totalFound: totalFound);
    } on DioException catch (e) {
      throw mapDioException(e);
    } catch (_) {
      throw const BooksApiException(type: ApiErrorType.unknown);
    }
  }

  /// Maps a [DioException] to a clear [BooksApiException] for the UI.
  static BooksApiException mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        return const BooksApiException(type: ApiErrorType.noInternet);
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const BooksApiException(type: ApiErrorType.timeout);
      case DioExceptionType.badResponse:
        return BooksApiException(
          type: ApiErrorType.server,
          statusCode: e.response?.statusCode,
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return const BooksApiException(type: ApiErrorType.unknown);
    }
  }
}
