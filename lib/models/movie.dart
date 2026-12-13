class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.rating,
    required this.year,
    required this.runtime,
    required this.genres,
    required this.overview,
    required this.releaseDate,
    required this.votes,
    this.language = 'English',
    this.status = 'Released',
    this.summary,
    required this.poster,
    this.backdrop,
  });

  final String id;
  final String title;
  final String year;
  final String runtime;
  final String overview;
  final String releaseDate;
  final String votes;
  final String language;
  final String status;
  final String poster;
  final String? summary;
  final String? backdrop;
  final List<String> genres;
  final double rating;

  String get coverImage => backdrop ?? poster;
  String get yearAndRuntime => '$year · $runtime';
}

typedef MovieFeed = ({
  Movie featured,
  List<Movie> trending,
  List<Movie> popular,
});
