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
    Duration genreTtl = const Duration(hours: 24),
  }) : _lists = TtlCache(listTtl),
       _movies = TtlCache(movieTtl, maxEntries: 5000),
       _genres = TtlCache(genreTtl);

  final TmdbClient tmdb;
  final TtlCache<Map<String, dynamic>> _lists;
  final TtlCache<MovieJson?> _movies;
  final TtlCache<Map<String, dynamic>> _genres;

  /// TMDB serves 20 results per page and at most 500 pages.
  static const tmdbPageSize = 20;
  static const tmdbMaxPages = 500;

  /// Collection pages searched when `q` and `collection` are combined.
  static const filterPages = 5;

  static const discoverRowSize = 10;

  static final _idPattern = RegExp(r'^[0-9]{1,10}$');
  static final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  Future<MovieJson> movie(String id) async {
    if (!_idPattern.hasMatch(id)) throw _notFound(id);
    final movie = await _guard(() => _movie(id));
    if (movie == null) throw _notFound(id);
    return movie;
  }

  Future<Map<String, Object>> discover() async {
    final [trending, popular] = await _guard(
      () => Future.wait([
        _discoverRow(Collection.trending),
        _discoverRow(Collection.popular),
      ]),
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
      'trending': trending.where(notFeatured).take(discoverRowSize).toList(),
      'popular': popular.where(notFeatured).take(discoverRowSize).toList(),
    };
  }

  /// Quick title suggestions from TMDB's first search page, with no detail
  /// calls. Exact and prefix title matches come first, the most voted first;
  /// other matches keep TMDB's relevance order.
  Future<Map<String, Object>> suggest(String query, {int limit = 8}) =>
      _guard(() async {
        final needle = query.toLowerCase();
        final results = _results(await _searchPage(query, 1));
        final ranked =
            [
              for (final (index, item) in results.indexed)
                (
                  item: item,
                  rank: _matchRank('${item['title']}', needle),
                  index: index,
                ),
            ]..sort((a, b) {
              if (a.rank != b.rank) return a.rank.compareTo(b.rank);
              if (a.rank < 2) {
                final votes = _votes(b.item).compareTo(_votes(a.item));
                if (votes != 0) return votes;
              }
              return a.index.compareTo(b.index);
            });
        return {
          'items': [
            for (final entry in ranked.take(limit)) _suggestion(entry.item),
          ],
        };
      });

  Future<Map<String, Object>> genres() => _guard(() async {
    final body = await _genres.get('movie', tmdb.genres);
    return {
      'items': [
        for (final genre in body['genres'] as List<dynamic>? ?? const [])
          if (genre is Map && genre['id'] is num && genre['name'] != null)
            {'id': (genre['id'] as num).toInt(), 'name': '${genre['name']}'},
      ],
    };
  });

  Future<Map<String, Object>> list({
    String? query,
    Collection? collection,
    int? genre,
    int page = 1,
    int pageSize = 20,
  }) => _guard(() async {
    final offset = (page - 1) * pageSize;
    final (results, total) = query != null && collection != null
        ? await _filteredCollection(collection, query, offset, pageSize)
        : await _pagedResults(
            switch ((query, genre)) {
              (final query?, _) => (page) => _searchPage(query, page),
              (_, final genre?) => (page) => _genrePage(genre, page),
              _ => (page) => _listPage(collection ?? Collection.popular, page),
            },
            offset,
            pageSize,
          );
    return {
      'items': await _hydrate(results),
      'page': page,
      'pageSize': pageSize,
      'total': total,
    };
  });

  /// TMDB cannot search inside a list, so this filters the list's first
  /// [filterPages] pages by title.
  Future<(List<Map<String, dynamic>>, int)> _filteredCollection(
    Collection collection,
    String query,
    int offset,
    int pageSize,
  ) async {
    final needle = query.toLowerCase();
    final pages = await Future.wait([
      for (var p = 1; p <= filterPages; p++) _listPage(collection, p),
    ]);
    final seen = <Object?>{};
    final matches = [
      for (final page in pages)
        for (final item in _results(page))
          if ('${item['title']}'.toLowerCase().contains(needle) &&
              seen.add(item['id']))
            item,
    ];
    return (matches.skip(offset).take(pageSize).toList(), matches.length);
  }

  /// Maps the requested window onto TMDB's fixed 20-result pages.
  Future<(List<Map<String, dynamic>>, int)> _pagedResults(
    Future<Map<String, dynamic>> Function(int page) fetchPage,
    int offset,
    int pageSize,
  ) async {
    final first = offset ~/ tmdbPageSize + 1;
    final last = (offset + pageSize - 1) ~/ tmdbPageSize + 1;
    if (first > tmdbMaxPages) return (<Map<String, dynamic>>[], 0);

    final pages = await Future.wait([
      for (var p = first; p <= last && p <= tmdbMaxPages; p++) fetchPage(p),
    ]);
    final results = [for (final page in pages) ..._results(page)];
    final start = offset - (first - 1) * tmdbPageSize;
    final reported = (pages.first['total_results'] as num?)?.toInt() ?? 0;
    return (
      results.skip(start).take(pageSize).toList(),
      reported.clamp(0, tmdbPageSize * tmdbMaxPages),
    );
  }

  /// Hydrates only what discover can show: one row plus a possible featured
  /// pick, so a cold start fetches about 24 movies instead of 40.
  Future<List<MovieJson>> _discoverRow(Collection collection) async {
    final results = _results(await _listPage(collection, 1));
    return _hydrate(results.take(discoverRowSize + 2).toList());
  }

  Future<Map<String, dynamic>> _listPage(Collection collection, int page) =>
      _lists.get(
        '${collection.name}:$page',
        () => switch (collection) {
          Collection.trending => tmdb.trending(page: page),
          Collection.popular => tmdb.popular(page: page),
        },
      );

  Future<Map<String, dynamic>> _genrePage(int genre, int page) =>
      _lists.get('genre:$genre:$page', () => tmdb.byGenre(genre, page: page));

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

  /// 0 for an exact title, 1 for a prefix, 2 for anything else.
  static int _matchRank(String title, String needle) {
    final lower = title.toLowerCase();
    if (lower == needle) return 0;
    return lower.startsWith(needle) ? 1 : 2;
  }

  static int _votes(Map<String, dynamic> item) =>
      (item['vote_count'] as num?)?.toInt() ?? 0;

  static MovieJson _suggestion(Map<String, dynamic> item) {
    final poster = item['poster_path'];
    final date = '${item['release_date'] ?? ''}';
    final rating = ((item['vote_average'] as num?)?.toDouble() ?? 0).clamp(
      0,
      10,
    );
    return {
      'id': '${item['id']}',
      'title': '${item['title'] ?? item['original_title'] ?? 'Untitled'}',
      'year': _datePattern.hasMatch(date)
          ? int.parse(date.substring(0, 4))
          : null,
      'posterUrl': poster is String && poster.isNotEmpty
          ? '${TmdbClient.imageBase}w92$poster'
          : null,
      'rating': (rating * 10).round() / 10,
    };
  }

  static ApiException _notFound(String id) =>
      ApiException(404, 'MOVIE_NOT_FOUND', 'No movie has the ID "$id".');

  /// Maps a TMDB movie details object to the contract's Movie. Returns null
  /// when TMDB has no poster for it.
  static MovieJson? toMovie(Map<String, dynamic> details) {
    final poster = details['poster_path'];
    if (poster is! String || poster.isEmpty) return null;
    final backdrop = details['backdrop_path'];
    final overview = '${details['overview'] ?? ''}'.trim();
    final tagline = '${details['tagline'] ?? ''}'.trim();
    final date = '${details['release_date'] ?? ''}';
    final runtime = (details['runtime'] as num?)?.toInt() ?? 0;
    final rating = ((details['vote_average'] as num?)?.toDouble() ?? 0).clamp(
      0,
      10,
    );
    return {
      'id': '${details['id']}',
      'title': '${details['title'] ?? details['original_title'] ?? 'Untitled'}',
      'posterUrl': '${TmdbClient.imageBase}w342$poster',
      'backdropUrl': backdrop is String && backdrop.isNotEmpty
          ? '${TmdbClient.imageBase}w780$backdrop'
          : null,
      'summary': tagline.isEmpty ? null : tagline,
      'overview': overview.isEmpty ? 'No overview available yet.' : overview,
      'genres': [
        for (final genre in (details['genres'] as List<dynamic>? ?? const []))
          if (genre is Map && genre['name'] != null) '${genre['name']}',
      ],
      'rating': (rating * 10).round() / 10,
      'releaseDate': _datePattern.hasMatch(date) ? date : null,
      'runtimeMinutes': runtime > 0 ? runtime : null,
      'originalLanguage': _language(details),
      'voteCount': (details['vote_count'] as num?)?.toInt() ?? 0,
      'status': '${details['status'] ?? 'Released'}',
    };
  }

  static String _language(Map<String, dynamic> details) {
    final code = '${details['original_language'] ?? ''}';
    for (final spoken
        in (details['spoken_languages'] as List<dynamic>? ?? const [])) {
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
