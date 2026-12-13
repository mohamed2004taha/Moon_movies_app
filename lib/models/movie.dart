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
  String get yearAndRuntime =>
      [year, runtime].where((part) => part.isNotEmpty).join(' · ');

  /// Builds a movie from the Moon API contract (`docs/moon-api.openapi.json`).
  factory Movie.fromApi(Map<String, dynamic> json) {
    final date = _parseDate(json['releaseDate'] as String?);
    final minutes = (json['runtimeMinutes'] as num?)?.toInt() ?? 0;
    final poster = json['posterUrl'] as String;
    final summary = json['summary'] as String?;
    return Movie(
      id: json['id'] as String,
      title: json['title'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      year: date == null ? '' : '${date.year}',
      runtime: minutes > 0 ? _formatRuntime(minutes) : '',
      genres: [
        for (final genre in json['genres'] as List? ?? const []) '$genre',
      ],
      overview: json['overview'] as String? ?? '',
      releaseDate: date == null ? 'TBA' : _formatDate(date),
      votes: _formatCount((json['voteCount'] as num?)?.toInt() ?? 0),
      language: json['originalLanguage'] as String? ?? 'Unknown',
      status: json['status'] as String? ?? 'Released',
      summary: summary == null || summary.isEmpty ? null : summary,
      poster: poster,
      backdrop: json['backdropUrl'] as String? ?? poster,
    );
  }

  /// Reads a movie saved by [toJson].
  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
    id: json['id'] as String,
    title: json['title'] as String,
    rating: (json['rating'] as num).toDouble(),
    year: json['year'] as String,
    runtime: json['runtime'] as String,
    genres: [for (final genre in json['genres'] as List) '$genre'],
    overview: json['overview'] as String,
    releaseDate: json['releaseDate'] as String,
    votes: json['votes'] as String,
    language: json['language'] as String? ?? 'English',
    status: json['status'] as String? ?? 'Released',
    summary: json['summary'] as String?,
    poster: json['poster'] as String,
    backdrop: json['backdrop'] as String?,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'rating': rating,
    'year': year,
    'runtime': runtime,
    'genres': genres,
    'overview': overview,
    'releaseDate': releaseDate,
    'votes': votes,
    'language': language,
    'status': status,
    'summary': summary,
    'poster': poster,
    'backdrop': backdrop,
  };

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Parses YYYY-MM-DD without time zone shifts.
  static ({int year, int month, int day})? _parseDate(String? value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value ?? '');
    if (match == null) return null;
    final month = int.parse(match[2]!);
    if (month < 1 || month > 12) return null;
    return (
      year: int.parse(match[1]!),
      month: month,
      day: int.parse(match[3]!),
    );
  }

  static String _formatDate(({int year, int month, int day}) date) =>
      '${_months[date.month - 1]} ${date.day}, ${date.year}';

  static String _formatRuntime(int minutes) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (hours == 0) return '${rest}m';
    return '${hours}h ${rest.toString().padLeft(2, '0')}m';
  }

  static String _formatCount(int count) => count.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
}

typedef MovieFeed = ({
  Movie featured,
  List<Movie> trending,
  List<Movie> popular,
});
