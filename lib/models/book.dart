/// Represents a book fetched from the Open Library API or stored locally.
class Book {
  final String id;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int editionCount;
  final int? pageCount;
  final List<String> subjects;

  const Book({
    required this.id,
    required this.title,
    required this.authors,
    this.firstPublishYear,
    this.coverId,
    this.editionCount = 1,
    this.pageCount,
    this.subjects = const [],
  });

  /// Returns the cover image URL from Open Library if [coverId] exists.
  String? get coverUrl => coverId != null
      ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
      : null;

  /// Joins author names cleanly for display.
  String get authorsText => authors.join(', ');

  /// Parses a book object from either Open Library API JSON or saved local JSON.
  factory Book.fromJson(Map<String, dynamic> json) {
    final rawAuthors = json['author_name'] ?? json['authors'];
    final parsedAuthors = rawAuthors is List
        ? rawAuthors.map((e) => e.toString()).toList()
        : <String>[];

    final rawSubjects = json['subject'] ?? json['subjects'];
    final parsedSubjects = rawSubjects is List
        ? rawSubjects.take(5).map((e) => e.toString()).toList()
        : <String>[];

    return Book(
      id: (json['key'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled Book').toString(),
      authors: parsedAuthors,
      firstPublishYear: json['first_publish_year'] as int?,
      coverId: (json['cover_i'] ?? json['coverId']) as int?,
      editionCount: (json['edition_count'] ?? json['editionCount'] ?? 1) as int,
      pageCount: (json['number_of_pages_median'] ?? json['pageCount']) as int?,
      subjects: parsedSubjects,
    );
  }

  /// Serializes this book so it can be persisted in SharedPreferences.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'authors': authors,
      'first_publish_year': firstPublishYear,
      'coverId': coverId,
      'editionCount': editionCount,
      'pageCount': pageCount,
      'subjects': subjects,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Book && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
