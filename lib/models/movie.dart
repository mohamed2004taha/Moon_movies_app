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
  final String id,
      title,
      year,
      runtime,
      overview,
      releaseDate,
      votes,
      language,
      status,
      poster;
  final String? summary, backdrop;
  final List<String> genres;
  final double rating;
}

typedef MovieFeed = ({
  Movie featured,
  List<Movie> trending,
  List<Movie> popular,
});
