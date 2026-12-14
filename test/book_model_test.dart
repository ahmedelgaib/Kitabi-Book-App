import 'package:books_app/models/book.dart';
import 'package:books_app/services/books_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Book model', () {
    test('fromJson parses Open Library response fields accurately', () {
      final json = {
        'key': '/works/OL12345W',
        'title': 'Clean Code',
        'author_name': ['Robert C. Martin'],
        'first_publish_year': 2008,
        'cover_i': 998877,
        'edition_count': 12,
        'number_of_pages_median': 464,
        'subject': ['Software', 'Programming', 'Design'],
      };

      final book = Book.fromJson(json);

      expect(book.id, '/works/OL12345W');
      expect(book.title, 'Clean Code');
      expect(book.authors, ['Robert C. Martin']);
      expect(book.firstPublishYear, 2008);
      expect(book.coverUrl, 'https://covers.openlibrary.org/b/id/998877-M.jpg');
      expect(book.editionCount, 12);
      expect(book.pageCount, 464);
      expect(book.subjects.length, 3);
    });

    test('toJson and fromJson round-trip preserves data', () {
      const original = Book(
        id: '/works/OL1W',
        title: 'Flutter in Action',
        authors: ['Eric Windmill'],
        firstPublishYear: 2019,
        coverId: 112233,
        editionCount: 3,
        pageCount: 368,
        subjects: ['Flutter', 'Mobile'],
      );

      final restored = Book.fromJson(original.toJson());

      expect(restored, original);
      expect(restored.title, original.title);
      expect(restored.authors, original.authors);
      expect(restored.coverId, original.coverId);
    });
  });

  group('BooksService.mapDioException', () {
    test('maps connectionError to noInternet', () {
      final ex = BooksService.mapDioException(
        DioException(
          requestOptions: RequestOptions(path: '/search.json'),
          type: DioExceptionType.connectionError,
        ),
      );
      expect(ex.type, ApiErrorType.noInternet);
    });

    test('maps timeout to timeout', () {
      final ex = BooksService.mapDioException(
        DioException(
          requestOptions: RequestOptions(path: '/search.json'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(ex.type, ApiErrorType.timeout);
    });

    test('maps badResponse to server with statusCode', () {
      final options = RequestOptions(path: '/search.json');
      final ex = BooksService.mapDioException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: options, statusCode: 503),
        ),
      );
      expect(ex.type, ApiErrorType.server);
      expect(ex.statusCode, 503);
    });
  });
}
