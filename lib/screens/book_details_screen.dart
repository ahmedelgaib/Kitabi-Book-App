import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../models/book.dart';
import '../providers/favorites_provider.dart';
import '../providers/service_providers.dart';
import '../providers/settings_provider.dart';
import '../widgets/ai_assistant_sheet.dart';
import '../widgets/book_cover_image.dart';

/// Displays full details, Hero cover animation, AI helper, and a reading note form.
class BookDetailsScreen extends ConsumerStatefulWidget {
  final Book book;

  const BookDetailsScreen({super.key, required this.book});

  @override
  ConsumerState<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends ConsumerState<BookDetailsScreen> {
  final _noteFormKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _noteController.text =
        ref.read(storageServiceProvider).getBookNote(widget.book.id);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveNote(AppStrings strings) async {
    if (!(_noteFormKey.currentState?.validate() ?? false)) return;

    await ref
        .read(storageServiceProvider)
        .saveBookNote(widget.book.id, _noteController.text);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(strings.noteSaved)),
    );
  }

  void _openAiForBook() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AiAssistantSheet(book: widget.book),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final favorites = ref.watch(favoritesProvider);
    final strings = AppStrings(settings.isArabic);
    final isFavorite = favorites.any((b) => b.id == widget.book.id);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.bookDetails),
        actions: [
          IconButton(
            tooltip: isFavorite
                ? strings.removeFromFavorites
                : strings.addToFavorites,
            onPressed: () =>
                ref.read(favoritesProvider.notifier).toggleFavorite(widget.book),
            icon: Icon(
              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFavorite ? colorScheme.error : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Hero(
                    tag: widget.book.id,
                    child: BookCoverImage(
                      coverUrl: widget.book.coverUrl,
                      width: 150,
                      height: 220,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.book.title,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.book.authorsText.isEmpty
                      ? strings.unknownAuthor
                      : widget.book.authorsText,
                  textAlign: TextAlign.center,
                  style: textTheme.titleSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    if (widget.book.firstPublishYear != null)
                      _InfoChip(
                        icon: Icons.calendar_today_rounded,
                        label:
                            '${strings.firstPublished}: ${widget.book.firstPublishYear}',
                      ),
                    _InfoChip(
                      icon: Icons.library_books_rounded,
                      label: '${widget.book.editionCount} ${strings.editions}',
                    ),
                    if (widget.book.pageCount != null)
                      _InfoChip(
                        icon: Icons.auto_stories_rounded,
                        label: '${widget.book.pageCount} ${strings.pages}',
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => ref
                            .read(favoritesProvider.notifier)
                            .toggleFavorite(widget.book),
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                        ),
                        label: Text(
                          isFavorite
                              ? strings.removeFromFavorites
                              : strings.addToFavorites,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _openAiForBook,
                        icon: const Icon(Icons.auto_awesome_rounded),
                        label: Text(strings.askAi),
                      ),
                    ),
                  ],
                ),
                if (widget.book.subjects.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    strings.subjects,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.book.subjects
                        .map((subject) => Chip(label: Text(subject)))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  strings.personalNoteTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Form(
                  key: _noteFormKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _noteController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: strings.personalNoteHint,
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return strings.noteErrorEmpty;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => _saveNote(strings),
                        icon: const Icon(Icons.bookmark_added_rounded),
                        label: Text(strings.saveNote),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(icon, size: 16, color: colorScheme.primary),
      label: Text(label),
    );
  }
}
