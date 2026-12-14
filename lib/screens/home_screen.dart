import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import '../core/router/app_router.dart';
import '../models/book.dart';
import '../providers/auth_provider.dart';
import '../providers/books_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/ai_assistant_sheet.dart';
import '../widgets/book_card.dart';
import '../widgets/featured_book_tile.dart';
import '../widgets/state_views.dart';

/// Main books discovery screen with search, categories, grid, and pagination.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(booksProvider).query;
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      ref.read(booksProvider.notifier).loadMore();
    }
  }

  void _search(String query) {
    _searchController.text = query;
    ref.read(booksProvider.notifier).fetchBooks(query: query);
  }

  void _openAiSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AiAssistantSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);
    final booksState = ref.watch(booksProvider);
    final favorites = ref.watch(favoritesProvider);
    final strings = AppStrings(settings.isArabic);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.discoverBooks),
            Text(
              strings.greeting(auth.userName),
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: strings.askAi,
            onPressed: _openAiSheet,
            icon: const Icon(Icons.auto_awesome_rounded),
          ),
          IconButton(
            tooltip: strings.favorites,
            onPressed: () => context.push(AppRoutes.favorites),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.favorite_outline_rounded),
                if (favorites.isNotEmpty)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${favorites.length}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onError,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: strings.settings,
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndCategories(strings, booksState.query),
          Expanded(
            child: _buildBody(booksState, favorites, strings),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndCategories(AppStrings strings, String activeQuery) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: strings.searchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                onPressed: () => _search(_searchController.text),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: strings.categoryQueries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = strings.categoryQueries[index];
                final isSelected =
                    activeQuery.toLowerCase() == category.toLowerCase();
                return FilterChip(
                  label: Text(strings.categoryLabel(category)),
                  selected: isSelected,
                  onSelected: (_) => _search(category),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BooksState booksState,
    List<Book> favorites,
    AppStrings strings,
  ) {
    if (booksState.isLoading && booksState.books.isEmpty) {
      return const LoadingView();
    }

    if (booksState.error != null && booksState.books.isEmpty) {
      return ErrorRetryView(
        exception: booksState.error!,
        strings: strings,
        onRetry: () => ref.read(booksProvider.notifier).fetchBooks(),
      );
    }

    if (booksState.books.isEmpty) {
      return EmptyStateView(
        title: strings.noBooksFound,
        subtitle: strings.emptyHint,
      );
    }

    final featuredCount = booksState.books.length >= 4 ? 4 : booksState.books.length;
    final featuredBooks = booksState.books.take(featuredCount).toList();
    final hasFooter = booksState.isLoadingMore || booksState.loadMoreFailed;

    return RefreshIndicator(
      onRefresh: () => ref.read(booksProvider.notifier).fetchBooks(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: 1 + booksState.books.length + (hasFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildFeaturedSection(featuredBooks, strings);
          }

          final bookIndex = index - 1;
          if (bookIndex < booksState.books.length) {
            final book = booksState.books[bookIndex];
            final isFav = favorites.any((item) => item.id == book.id);
            return BookCard(
              book: book,
              isFavorite: isFav,
              strings: strings,
              onTap: () => context.push(AppRoutes.details, extra: book),
              onFavoriteTap: () =>
                  ref.read(favoritesProvider.notifier).toggleFavorite(book),
            );
          }

          return _buildPaginationFooter(booksState, strings);
        },
      ),
    );
  }

  Widget _buildFeaturedSection(List<Book> featuredBooks, AppStrings strings) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.featuredPicks,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 700
                ? 4
                : (constraints.maxWidth > 480 ? 3 : 2);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: featuredBooks.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (context, index) {
                final book = featuredBooks[index];
                return FeaturedBookTile(
                  book: book,
                  strings: strings,
                  onTap: () => context.push(AppRoutes.details, extra: book),
                );
              },
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          strings.allBooks,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildPaginationFooter(BooksState booksState, AppStrings strings) {
    if (booksState.loadMoreFailed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(strings.paginationError),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => ref.read(booksProvider.notifier).loadMore(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(strings.retry),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text(strings.loadingMore),
        ],
      ),
    );
  }
}
