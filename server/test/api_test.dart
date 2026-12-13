import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:moon_server/moon_server.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

/// In-memory stand-in for TMDB.
class FakeTmdb {
  bool down = false;
  int detailCalls = 0;
  String? lastAuth;

  final movies = <int, Map<String, Object?>>{
    for (var i = 1; i <= 45; i++)
      i: {
        'id': i,
        'title': i == 7 ? 'Orbital Horizon' : 'Movie $i',
        'poster_path': i == 13 ? null : '/p$i.jpg',
        'backdrop_path': i == 1 ? null : '/b$i.jpg',
        'overview': 'Overview $i',
        'tagline': i == 2 ? 'Tagline two' : '',
        'genres': [
          {'id': 1, 'name': 'Drama'},
        ],
        'vote_average': 7.456,
        'vote_count': 1000 + i,
        'release_date': '2025-01-${(i % 28 + 1).toString().padLeft(2, '0')}',
        'runtime': i == 3 ? 0 : 100 + i,
        'original_language': 'en',
        'spoken_languages': [
          {'iso_639_1': 'en', 'english_name': 'English'},
        ],
        'status': 'Released',
      },
  };

  Map<String, Object?> _page(List<int> ids, int page) {
    final slice = ids.skip((page - 1) * 20).take(20);
    return {
      'page': page,
      'total_results': ids.length,
      'results': [
        for (final id in slice)
          {
            'id': id,
            'title': movies[id]!['title'],
            'poster_path': movies[id]!['poster_path'],
          },
      ],
    };
  }

  late final client = MockClient((request) async {
    lastAuth = request.headers['authorization'];
    if (down) return http.Response('{}', 503);
    final path = request.url.path.replaceFirst('/3/', '');
    final page = int.tryParse(request.url.queryParameters['page'] ?? '1') ?? 1;
    Object? body;
    if (path == 'trending/movie/week') {
      body = _page([for (var i = 1; i <= 45; i++) i], page);
    } else if (path == 'movie/popular') {
      body = _page([for (var i = 45; i >= 1; i--) i], page);
    } else if (path == 'search/movie') {
      final q = request.url.queryParameters['query']!.toLowerCase();
      body = _page([
        for (final e in movies.entries)
          if ('${e.value['title']}'.toLowerCase().contains(q)) e.key,
      ], page);
    } else if (path.startsWith('movie/')) {
      detailCalls++;
      body = movies[int.tryParse(path.substring(6))];
    }
    if (body == null) return http.Response('{"status_code":34}', 404);
    return http.Response(jsonEncode(body), 200);
  });
}

void main() {
  late FakeTmdb tmdb;
  late Handler handler;

  setUp(() {
    tmdb = FakeTmdb();
    handler = buildHandler(
      Catalog(TmdbClient(token: 'eyJ.test.token', client: tmdb.client)),
      allowedOrigins: ['http://localhost:5000'],
    );
  });

  Future<(int, dynamic, Response)> get(
    String path, {
    Map<String, String>? headers,
  }) async {
    final response = await handler(
      Request('GET', Uri.parse('http://moon.test$path'), headers: headers),
    );
    final text = await response.readAsString();
    return (
      response.statusCode,
      text.isEmpty ? null : jsonDecode(text),
      response,
    );
  }

  test('discover returns a featured movie and both collections', () async {
    final (status, body, _) = await get('/v1/discover');
    expect(status, 200);
    expect(
      body['featured']['id'],
      '2',
      reason: 'first trending with a backdrop',
    );
    expect(body['trending'], hasLength(10));
    expect(body['popular'], hasLength(10));
    expect(
      (body['trending'] as List).map((m) => m['id']),
      isNot(contains('2')),
    );
    expect(tmdb.lastAuth, 'Bearer eyJ.test.token');
  });

  test('discover only loads details for what it shows', () async {
    await get('/v1/discover');
    expect(tmdb.detailCalls, lessThanOrEqualTo(24));
  });

  test('gzips JSON for clients that accept it', () async {
    final response = await handler(
      Request(
        'GET',
        Uri.parse('http://moon.test/v1/discover'),
        headers: {'accept-encoding': 'gzip, deflate'},
      ),
    );
    expect(response.headers['content-encoding'], 'gzip');
    final bytes = await response.read().expand((chunk) => chunk).toList();
    final body = jsonDecode(utf8.decode(gzip.decode(bytes)));
    expect(body['trending'], hasLength(10));
  });

  test('maps TMDB fields to the contract', () async {
    final (status, movie, _) = await get('/v1/movies/2');
    expect(status, 200);
    expect(movie, {
      'id': '2',
      'title': 'Movie 2',
      'posterUrl': 'https://image.tmdb.org/t/p/w342/p2.jpg',
      'backdropUrl': 'https://image.tmdb.org/t/p/w780/b2.jpg',
      'summary': 'Tagline two',
      'overview': 'Overview 2',
      'genres': ['Drama'],
      'rating': 7.5,
      'releaseDate': '2025-01-03',
      'runtimeMinutes': 102,
      'originalLanguage': 'English',
      'voteCount': 1002,
      'status': 'Released',
    });
    final (_, three, _) = await get('/v1/movies/3');
    expect(three['runtimeMinutes'], isNull);
  });

  test('the same movie matches across discovery, search and details', () async {
    final (_, search, _) = await get('/v1/movies?q=%20orbital%20');
    expect(search['items'], hasLength(1));
    final (_, details, _) = await get('/v1/movies/7');
    expect(search['items'][0], details);
  });

  test('pages through a collection in stable order', () async {
    final (_, first, _) = await get(
      '/v1/movies?collection=trending&pageSize=15',
    );
    final (_, second, _) = await get(
      '/v1/movies?collection=trending&page=2&pageSize=15',
    );
    expect(first['total'], 45);
    expect(first['page'], 1);
    expect(
      [for (final m in first['items']) m['id']],
      [
        for (var i = 1; i <= 15; i++)
          if (i != 13) '$i',
      ],
    );
    expect(
      [for (final m in second['items']) m['id']],
      [for (var i = 16; i <= 30; i++) '$i'],
    );
  });

  test('omitting q browses popular movies', () async {
    final (status, body, _) = await get('/v1/movies');
    expect(status, 200);
    expect(body['items'][0]['id'], '45');
    expect(body['pageSize'], 20);
  });

  test('filters a collection by title', () async {
    final (_, body, _) = await get('/v1/movies?collection=popular&q=movie%204');
    expect(
      [for (final m in body['items']) m['id']],
      ['45', '44', '43', '42', '41', '40', '4'],
    );
  });

  test('a search with no results is an empty page', () async {
    final (status, body, _) = await get('/v1/movies?q=zzz');
    expect(status, 200);
    expect(body['items'], isEmpty);
    expect(body['total'], 0);
  });

  test('rejects bad parameters with 400', () async {
    for (final query in [
      'q=%20%20',
      'collection=new',
      'page=0',
      'pageSize=51',
      'page=x',
    ]) {
      final (status, body, _) = await get('/v1/movies?$query');
      expect(status, 400, reason: query);
      expect(body['code'], isNotEmpty);
      expect(body['message'], isNotEmpty);
    }
  });

  test('missing movies and routes return 404', () async {
    for (final path in [
      '/v1/movies/999',
      '/v1/movies/orbital',
      '/v2/nothing',
    ]) {
      final (status, body, _) = await get(path);
      expect(status, 404, reason: path);
      expect(body['code'], isNotEmpty);
    }
  });

  test('an outage returns 503 and recovers', () async {
    tmdb.down = true;
    expect((await get('/v1/discover')).$1, 503);
    expect((await get('/v1/movies/5')).$1, 503);
    tmdb.down = false;
    expect((await get('/v1/discover')).$1, 200);
    expect((await get('/v1/movies/5')).$1, 200);
  });

  test('caches movie details', () async {
    await get('/v1/discover');
    final calls = tmdb.detailCalls;
    await get('/v1/discover');
    await get('/v1/movies/2');
    expect(tmdb.detailCalls, calls);
  });

  test('allows configured CORS origins only', () async {
    final (_, _, allowed) = await get(
      '/v1/discover',
      headers: {'origin': 'http://localhost:5000'},
    );
    expect(
      allowed.headers['access-control-allow-origin'],
      'http://localhost:5000',
    );
    final (_, _, other) = await get(
      '/v1/discover',
      headers: {'origin': 'https://evil.test'},
    );
    expect(other.headers['access-control-allow-origin'], isNull);
    final preflight = await handler(
      Request(
        'OPTIONS',
        Uri.parse('http://moon.test/v1/movies'),
        headers: {'origin': 'http://localhost:5000'},
      ),
    );
    expect(preflight.statusCode, 204);
  });

  test('uses api_key for v3 keys', () async {
    Uri? seen;
    final client = TmdbClient(
      token: 'abc123',
      client: MockClient((request) async {
        seen = request.url;
        return http.Response('{"results":[]}', 200);
      }),
    );
    await client.popular();
    expect(seen!.queryParameters['api_key'], 'abc123');
  });
}
