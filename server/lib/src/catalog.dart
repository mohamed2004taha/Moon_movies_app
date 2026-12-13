import 'cache.dart';
import 'tmdb_client.dart';

/// A request error that the API turns into a JSON error response.
class ApiException implements Exception {
  const ApiException(this.status, this.code, this.message);
  final int status;
  final String code;
  final String message;

  static const unavailable = ApiException(
    503,
    'SERVICE_UNAVAILABLE',
    'The movie service is temporarily unavailable. Try again shortly.',
  );

  Map<String, String> toJson() => {'code': code, 'message': message};

  @override
  String toString() => 'ApiException($status, $code)';
}

enum Collection { trending, popular }

typedef MovieJson = Map<String, Object?>;

/// Builds contract-shaped movies from TMDB and caches them.
class Catalog {
  Catalog(
    this.tmdb, {
    Duration listTtl = const Duration(minutes: 10),
    Duration movieTtl = const Duration(hours: 6),
  }) : _lists = TtlCache(listTtl),
       _movies = TtlCache(movieTtl, maxEntries: 5000);

  final TmdbClient tmdb;
  final TtlCache<Map<String, dynamic>> _lists;
  final TtlCache<MovieJson?> _movies;

  /// TMDB serves 20 results per page and at most 500 pages.
  static const tmdbPageSize = 20;
  static const tmdbMaxPages = 500;

  /// Collection pages searched when `q` and `collection` are combined.
  static const filterPages = 5;

  static final _idPattern = RegExp(r'^[0-9]{1,10}$');

  Future<MovieJson> movie(String id) async {
    if (!_idPattern.hasMatch(id)) throw _notFound(id);
    final movie = await _guard(() => _movie(id));
    if (movie == null) throw _notFound(id);
    return movie;
  }

  Future<Map<String, Object>> discover() async {
    final (trending, popular) = await _guard(
      () async => (
        await _hydrate(await _listResults(Collection.trending, 1)),
        await _hydrate(await _listResults(Collection.popular, 1)),
      ),
    );
    final all = [...trending, ...popular];
    if (all.isEmpty) throw ApiException.unavailable;
    final featured = all.firstWhere(
      (movie) => movie['backdropUrl'] != null,
      orElse: () => all.first,
    );
    bool notFeatured(MovieJson movie) => movie['id'] != featured['id'];
    return {
      'featured': featured,
      'trending': trending.where(notFeatured).take(10).toList(),
      'popular': popular.where(notFeatured).take(10).toList(),
    };
  }

  Future<Map<String, Object>> list({
    String? query,
    Collection? collection,
    int page = 1,
    int pageSize = 20,
  }) => _guard(() async {
    final offset = (page - 1) * pageSize;
    final List<Map<String, dynamic>> window;
    final int total;

    if (query != null && collection != null) {
      // TMDB cannot search inside a list, so filter its first pages.
      final needle = query.toLowerCase();
      final pages = await Future.wait([
        for (var p = 1; p <= filterPages; p++) _listPage(collection, p),
      ]);
      final seen = <Object?>{};
      final matches = [
        for (final p in pages)
          for (final item in _results(p))
            if ('${item['title']}'.toLowerCase().contains(needle) &&
                seen.add(item['id']))
              item,
      ];
      total = matches.length;
      window = matches.skip(offset).take(pageSize).toList();
    } else {
      final first = offset ~/ tmdbPageSize + 1;
      final last = (offset + pageSize - 1) ~/ tmdbPageSize + 1;
      if (first > tmdbMaxPages) {
        return {
          'items': <MovieJson>[],
          'page': page,
          'pageSize': pageSize,
          'total': 0,
        };
      }
      final pages = await Future.wait([
        for (var p = first; p <= last && p <= tmdbMaxPages; p++)
          query != null
              ? _searchPage(query, p)
              : _listPage(collection ?? Collection.popular, p),
      ]);
      final results = [for (final p in pages) ..._results(p)];
      final start = offset - (first - 1) * tmdbPageSize;
      window = results.skip(start).take(pageSize).toList();
      final reported = (pages.first['total_results'] as num?)?.toInt() ?? 0;
      total = reported.clamp(0, tmdbPageSize * tmdbMaxPages);
    }

    return {
      'items': await _hydrate(window),
      'page': page,
      'pageSize': pageSize,
      'total': total,
    };
  });

  Future<List<Map<String, dynamic>>> _listResults(
    Collection c,
    int page,
  ) async => _results(await _listPage(c, page));

  Future<Map<String, dynamic>> _listPage(Collection c, int page) =>
      _lists.get('${c.name}:$page', () {
        return switch (c) {
          Collection.trending => tmdb.trending(page: page),
          Collection.popular => tmdb.popular(page: page),
        };
      });

  Future<Map<String, dynamic>> _searchPage(String query, int page) =>
      _lists.get(
        'search:${query.toLowerCase()}:$page',
        () => tmdb.search(query, page: page),
      );

  static List<Map<String, dynamic>> _results(Map<String, dynamic> page) => [
    for (final item in (page['results'] as List<dynamic>? ?? const []))
      if (item is Map<String, dynamic>) item,
  ];

  /// Loads full details for each list result, keeping order and dropping
  /// titles without a poster or that no longer exist.
  Future<List<MovieJson>> _hydrate(List<Map<String, dynamic>> results) async {
    final movies = await Future.wait([
      for (final item in results)
        if (item['poster_path'] != null && item['id'] != null)
          _movie('${item['id']}'),
    ]);
    return movies.nonNulls.toList();
  }

  Future<MovieJson?> _movie(String id) => _movies.get(id, () async {
    try {
      return toMovie(await tmdb.movie(id));
    } on TmdbException catch (error) {
      if (error.notFound) return null;
      rethrow;
    }
  });

  static Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on TmdbException {
      throw ApiException.unavailable;
    }
  }

  static ApiException _notFound(String id) =>
      ApiException(404, 'MOVIE_NOT_FOUND', 'No movie has the ID "$id".');

  /// Maps a TMDB movie details object to the contract's Movie. Returns null
  /// when TMDB has no poster for it.
  static MovieJson? toMovie(Map<String, dynamic> m) {
    final poster = m['poster_path'];
    if (poster is! String || poster.isEmpty) return null;
    final backdrop = m['backdrop_path'];
    final overview = '${m['overview'] ?? ''}'.trim();
    final tagline = '${m['tagline'] ?? ''}'.trim();
    final date = '${m['release_date'] ?? ''}';
    final runtime = (m['runtime'] as num?)?.toInt() ?? 0;
    final rating = ((m['vote_average'] as num?)?.toDouble() ?? 0).clamp(0, 10);
    return {
      'id': '${m['id']}',
      'title': '${m['title'] ?? m['original_title'] ?? 'Untitled'}',
      'posterUrl': '${TmdbClient.imageBase}w500$poster',
      'backdropUrl': backdrop is String && backdrop.isNotEmpty
          ? '${TmdbClient.imageBase}w1280$backdrop'
          : null,
      'summary': tagline.isEmpty ? null : tagline,
      'overview': overview.isEmpty ? 'No overview available yet.' : overview,
      'genres': [
        for (final genre in (m['genres'] as List<dynamic>? ?? const []))
          if (genre is Map && genre['name'] != null) '${genre['name']}',
      ],
      'rating': (rating * 10).round() / 10,
      'releaseDate': RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)
          ? date
          : null,
      'runtimeMinutes': runtime > 0 ? runtime : null,
      'originalLanguage': _language(m),
      'voteCount': (m['vote_count'] as num?)?.toInt() ?? 0,
      'status': '${m['status'] ?? 'Released'}',
    };
  }

  static String _language(Map<String, dynamic> m) {
    final code = '${m['original_language'] ?? ''}';
    for (final spoken
        in (m['spoken_languages'] as List<dynamic>? ?? const [])) {
      if (spoken is Map && spoken['iso_639_1'] == code) {
        final name = '${spoken['english_name'] ?? ''}';
        if (name.isNotEmpty) return name;
      }
    }
    return _languageNames[code] ??
        (code.isEmpty ? 'Unknown' : code.toUpperCase());
  }

  static const _languageNames = {
    'en': 'English',
    'ar': 'Arabic',
    'fr': 'French',
    'es': 'Spanish',
    'de': 'German',
    'it': 'Italian',
    'ja': 'Japanese',
    'ko': 'Korean',
    'zh': 'Chinese',
    'cn': 'Cantonese',
    'hi': 'Hindi',
    'pt': 'Portuguese',
    'ru': 'Russian',
    'tr': 'Turkish',
    'sv': 'Swedish',
    'da': 'Danish',
    'no': 'Norwegian',
    'nl': 'Dutch',
    'pl': 'Polish',
    'th': 'Thai',
    'id': 'Indonesian',
    'te': 'Telugu',
    'ta': 'Tamil',
    'ml': 'Malayalam',
  };
}
