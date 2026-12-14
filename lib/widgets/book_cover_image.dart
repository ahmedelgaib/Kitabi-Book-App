import 'package:flutter/material.dart';

/// Displays a book cover from Open Library or falls back to a local asset.
class BookCoverImage extends StatelessWidget {
  final String? coverUrl;
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const BookCoverImage({
    super.key,
    required this.coverUrl,
    this.width = 72,
    this.height = 104,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Image.asset(
      'assets/images/book_placeholder.png',
      width: width,
      height: height,
      fit: BoxFit.cover,
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: coverUrl == null
          ? placeholder
          : Image.network(
              coverUrl!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => placeholder,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return SizedBox(
                  width: width,
                  height: height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
