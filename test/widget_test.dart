import 'package:books_app/main.dart';
import 'package:books_app/models/book.dart';
import 'package:books_app/providers/service_providers.dart';
import 'package:books_app/services/books_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBooksService extends BooksService {
  final BooksPageResult? result;
  final BooksApiException? exception;

  _FakeBooksService({this.result, this.exception});

  @override
  Future<BooksPageResult> searchBooks({
    required String query,
    int page = 1,
    int limit = 15,
  }) async {
    if (exception != null) throw exception!;
    return result ??
        const BooksPageResult(
          books: [
            Book(
              id: '/works/OL1W',
              title: 'Pragmatic Flutter',
              authors: ['Jane Doe'],
              firstPublishYear: 2024,
              editionCount: 2,
            ),
            Book(
              id: '/works/OL2W',
              title: 'Dart Mastery',
              authors: ['John Smith'],
              firstPublishYear: 2023,
              editionCount: 5,
            ),
          ],
          totalFound: 2,
        );
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Route guard opens LoginScreen, validates form, and enters Home',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          booksServiceProvider.overrideWithValue(_FakeBooksService()),
        ],
        child: const BooksApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Kitabi'), findsOneWidget);

    await tester.tap(find.text('Start Reading'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Ahmed');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'ahmed@example.com',
    );
    await tester.tap(find.text('Start Reading'));
    await tester.pumpAndSettle();

    expect(find.text('Discover Books'), findsOneWidget);
    expect(find.text('Pragmatic Flutter'), findsWidgets);
  });

  testWidgets('Shows clear error message and Retry button when API fails',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'is_logged_in': true,
      'user_name': 'Ahmed',
      'user_email': 'ahmed@example.com',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          booksServiceProvider.overrideWithValue(
            _FakeBooksService(
              exception: const BooksApiException(type: ApiErrorType.noInternet),
            ),
          ),
        ],
        child: const BooksApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No internet connection. Please check your network and try again.'),
      findsOneWidget,
    );
    expect(find.text('Try Again'), findsOneWidget);
  });

  testWidgets('Renders HomeScreen cleanly on small and large screens',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'is_logged_in': true,
      'user_name': 'Ahmed',
      'user_email': 'ahmed@example.com',
    });
    final prefs = await SharedPreferences.getInstance();

    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          booksServiceProvider.overrideWithValue(_FakeBooksService()),
        ],
        child: const BooksApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Discover Books'), findsOneWidget);

    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();
    expect(find.text('Discover Books'), findsOneWidget);
  });

  testWidgets('Shows empty state when API returns no books', (tester) async {
    SharedPreferences.setMockInitialValues({
      'is_logged_in': true,
      'user_name': 'Ahmed',
      'user_email': 'ahmed@example.com',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          booksServiceProvider.overrideWithValue(
            _FakeBooksService(
              result: const BooksPageResult(books: [], totalFound: 0),
            ),
          ),
        ],
        child: const BooksApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No books found matching your search'), findsOneWidget);
  });
}
