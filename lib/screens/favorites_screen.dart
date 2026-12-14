import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import '../core/router/app_router.dart';
import '../providers/favorites_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/book_card.dart';
import '../widgets/state_views.dart';

/// Displays locally persisted favorite books from [SharedPreferences].
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final isArabic = ref.watch(settingsProvider).isArabic;
    final strings = AppStrings(isArabic);

    return Scaffold(
      appBar: AppBar(title: Text(strings.favorites)),
      body: favorites.isEmpty
          ? EmptyStateView(
              title: strings.noFavorites,
              subtitle: strings.noFavoritesHint,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final book = favorites[index];
                return BookCard(
                  book: book,
                  isFavorite: true,
                  strings: strings,
                  onTap: () => context.push(AppRoutes.details, extra: book),
                  onFavoriteTap: () =>
                      ref.read(favoritesProvider.notifier).toggleFavorite(book),
                );
              },
            ),
    );
  }
}
