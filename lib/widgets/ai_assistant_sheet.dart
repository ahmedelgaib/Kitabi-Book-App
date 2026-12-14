import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../models/book.dart';
import '../providers/service_providers.dart';
import '../providers/settings_provider.dart';
import '../services/books_service.dart';

/// Bonus modal bottom sheet allowing users to ask AI about a book.
class AiAssistantSheet extends ConsumerStatefulWidget {
  final Book? book;

  const AiAssistantSheet({super.key, this.book});

  @override
  ConsumerState<AiAssistantSheet> createState() => _AiAssistantSheetState();
}

class _AiAssistantSheetState extends ConsumerState<AiAssistantSheet> {
  final _questionController = TextEditingController();
  bool _isLoading = false;
  String? _answer;
  String? _error;

  @override
  void initState() {
    super.initState();
    final isArabic = ref.read(settingsProvider).isArabic;
    final strings = AppStrings(isArabic);
    _questionController.text =
        widget.book != null ? strings.aiDefaultQuestion : '';
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _askAi() async {
    final question = _questionController.text.trim();
    if (question.isEmpty) return;

    final settings = ref.read(settingsProvider);
    final strings = AppStrings(settings.isArabic);

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final reply = await ref.read(aiServiceProvider).askAboutBook(
            book: widget.book,
            question: question,
            apiKey: settings.geminiApiKey,
            isArabic: settings.isArabic,
          );
      if (!mounted) return;
      setState(() {
        _answer = reply;
        _isLoading = false;
      });
    } on BooksApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.type == ApiErrorType.noInternet
            ? strings.errNoInternet
            : strings.errServer(e.statusCode);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.isArabic);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.aiAssistantTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _questionController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: strings.aiPromptHint,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _askAi,
              icon: const Icon(Icons.send_rounded),
              label: Text(_isLoading ? strings.aiThinking : strings.send),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(
                _error!,
                style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
              ),
            ],
            if (_answer != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(_answer!, style: textTheme.bodyMedium),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
