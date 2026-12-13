class MovieSuggestion {
  const MovieSuggestion({
    required this.id,
    required this.title,
    required this.rating,
    this.year,
    this.poster,
  });

  factory MovieSuggestion.fromApi(Map<String, dynamic> json) => MovieSuggestion(
    id: json['id'] as String,
    title: json['title'] as String,
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    year: (json['year'] as num?)?.toInt(),
    poster: json['posterUrl'] as String?,
  );

  final String id;
  final String title;
  final double rating;
  final int? year;

  // URL or asset path.
  final String? poster;
}

// Exact title first, then titles starting with the query, then the rest.
List<T> rankByTitle<T>(
  Iterable<T> items,
  String query,
  String Function(T) title,
) {
  final needle = query.trim().toLowerCase();
  int rank(T item) {
    final lower = title(item).toLowerCase();
    if (lower == needle) return 0;
    return lower.startsWith(needle) ? 1 : 2;
  }

  final indexed = [
    for (final (index, item) in items.indexed)
      if (title(item).toLowerCase().contains(needle)) (index, item),
  ];
  indexed.sort((a, b) {
    final byRank = rank(a.$2).compareTo(rank(b.$2));
    return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
  });
  return [for (final (_, item) in indexed) item];
}
