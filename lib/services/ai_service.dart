import 'package:dio/dio.dart';

import '../models/book.dart';
import 'books_service.dart';

/// Bonus AI service that sends POST requests to the Gemini API via [Dio].
///
/// Falls back to a clear smart overview when no API key is configured,
/// so the feature remains usable offline or during an exam demo.
class AiService {
  final Dio _dio;

  AiService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
              ),
            );

  /// Asks Gemini AI a question about [book] (or general reading advice).
  Future<String> askAboutBook({
    required Book? book,
    required String question,
    required String apiKey,
    required bool isArabic,
  }) async {
    if (apiKey.trim().isEmpty) {
      return _buildSmartLocalInsight(
        book: book,
        question: question,
        isArabic: isArabic,
      );
    }

    final contextPrompt = book == null
        ? question
        : 'Book title: "${book.title}" by ${book.authorsText.isEmpty ? "Unknown" : book.authorsText} '
            '(published ${book.firstPublishYear ?? "N/A"}). '
            'Subjects: ${book.subjects.join(", ")}.\n'
            'User question: $question\n'
            'Answer concisely in ${isArabic ? "Arabic" : "English"}.';

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent',
        queryParameters: {'key': apiKey.trim()},
        data: {
          'contents': [
            {
              'parts': [
                {'text': contextPrompt},
              ],
            },
          ],
        },
      );

      final candidates = response.data?['candidates'] as List<dynamic>?;
      final content = candidates?.firstOrNull?['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      final text = parts?.firstOrNull?['text']?.toString();

      if (text == null || text.trim().isEmpty) {
        throw const BooksApiException(type: ApiErrorType.unknown);
      }
      return text.trim();
    } on DioException catch (e) {
      throw BooksService.mapDioException(e);
    }
  }

  String _buildSmartLocalInsight({
    required Book? book,
    required String question,
    required bool isArabic,
  }) {
    if (book == null) {
      return isArabic
          ? 'نصيحة ذكية: جرّب البحث عن موضوع تحبه مثل "programming" أو "science"، '
              'ويمكنك إضافة مفتاح Gemini API من الإعدادات لتفعيل الردود المباشرة من الذكاء الاصطناعي.'
          : 'Smart tip: Try searching a topic like "programming" or "science". '
              'You can also add a free Gemini API key in Settings to enable live AI responses.';
    }

    final author = book.authorsText.isEmpty
        ? (isArabic ? 'مؤلف غير معروف' : 'Unknown Author')
        : book.authorsText;
    final topics = book.subjects.isEmpty
        ? (isArabic ? 'موضوعات عامة' : 'general topics')
        : book.subjects.take(3).join(', ');

    return isArabic
        ? '📖 نظرة سريعة على "${book.title}":\n'
            '• المؤلف: $author\n'
            '• سنة النشر الأولى: ${book.firstPublishYear ?? "غير متوفرة"}\n'
            '• المحاور الرئيسية: $topics\n\n'
            'ملاحظة: أضف مفتاح Gemini API في الإعدادات للحصول على إجابة ذكاء اصطناعي مخصصة لسؤالك: "$question".'
        : '📖 Quick Insight for "${book.title}":\n'
            '• Author: $author\n'
            '• First published: ${book.firstPublishYear ?? "N/A"}\n'
            '• Key topics: $topics\n\n'
            'Tip: Add a Gemini API key in Settings to get a live AI answer for: "$question".';
  }
}
