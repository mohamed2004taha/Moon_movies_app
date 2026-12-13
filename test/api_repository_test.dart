import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:moon_app/models/genre.dart';
import 'package:moon_app/models/movie.dart';
import 'package:moon_app/services/api_movie_repository.dart';
import 'package:moon_app/services/movie_repository.dart';

Map<String, Object?> apiMovie(String id, {String title = 'Orbital Horizon'}) =>
    {
      'id': id,
      'title': title,
      'posterUrl': 'https://image.tmdb.org/t/p/w500/$id.jpg',
      'backdropUrl': null,
      'summary': null,
      'overview': 'A deep-space crew investigates a signal.',
      'genres': ['Sci-Fi', 'Thriller'],
      'rating': 8.4,
      'releaseDate': '2025-11-04',
      'runtimeMinutes': 138,
      'originalLanguage': 'English',
      'voteCount': 1234567,
      'status': 'Released',
    };

void main() {
  test('maps the API movie to display fields', () {
    final movie = Movie.fromApi(apiMovie('550'));
    expect(movie.year, '2025');
    expect(movie.runtime, '2h 18m');
    expect(movie.releaseDate, 'Nov 4, 2025');
    expect(movie.votes, '1,234,567');
    expect(movie.backdrop, movie.poster, reason: 'falls back to the poster');
    expect(movie.yearAndRuntime, '2025 · 2h 18m');

    final sparse = Movie.fromApi({
      ...apiMovie('1'),
      'releaseDate': null,
      'runtimeMinutes': null,
      'summary': '',
    });
    expect(sparse.yearAndRuntime, '');
    expect(sparse.releaseDate, 'TBA');
    expect(sparse.summary, isNull);
  });

  test('saved movies round-trip through JSON', () {
    final movie = Movie.fromApi(apiMovie('550'));
    final copy = Movie.fromJson(
      jsonDecode(jsonEncode(movie.toJson())) as Map<String, dynamic>,
    );
    expect(copy.toJson(), movie.toJson());
  });

  group('ApiMovieRepository', () {
    final requests = <Uri>[];
    late ApiMovieRepository repository;

    setUp(() {
      requests.clear();
      repository = ApiMovieRepository(
        'https://api.moon.test/v1',
        client: MockClient((request) async {
          requests.add(request.url);
          final path = request.url.path;
          if (path == '/v1/discover') {
            return http.Response(
              jsonEncode({
                'featured': apiMovie('1'),
                'trending': [apiMovie('2')],
                'popular': [apiMovie('3'), apiMovie('4')],
              }),
              200,
            );
          }
          if (path == '/v1/movies') {
            return http.Response(
              jsonEncode({
                'items': [apiMovie('5')],
                'page': 1,
                'pageSize': 40,
                'total': 1,
              }),
              200,
            );
          }
          if (path == '/v1/suggest') {
            return http.Response(
              jsonEncode({
                'items': [
                  {
                    'id': '7',
                    'title': 'Orbital Horizon',
                    'year': 2025,
                    'posterUrl': null,
                    'rating': 8.4,
                  },
                ],
              }),
              200,
            );
          }
          if (path == '/v1/genres') {
            return http.Response(
              jsonEncode({
                'items': [
                  {'id': 28, 'name': 'Action'},
                ],
              }),
              200,
            );
          }
          if (path == '/v1/movies/broken') {
            return http.Response(
              '{"code":"SERVICE_UNAVAILABLE","message":"Later."}',
              503,
            );
          }
          return http.Response('{"code":"NOT_FOUND","message":"No."}', 404);
        }),
      );
    });

    test('discover', () async {
      final feed = await repository.discover();
      expect(feed.featured.id, '1');
      expect(feed.trending.single.id, '2');
      expect(feed.popular.map((m) => m.id), ['3', '4']);
    });

    test('search, browse and collections', () async {
      await repository.search('  orbital ');
      await repository.search('');
      await repository.collection(MovieCollection.popular);
      expect(requests.map((uri) => uri.queryParameters), [
        {'q': 'orbital', 'pageSize': '40'},
        {'pageSize': '40'},
        {'collection': 'popular', 'pageSize': '40'},
      ]);
    });

    test('suggestions, genres and genre pages', () async {
      final suggestion = (await repository.suggest(' orb ')).single;
      expect(suggestion.title, 'Orbital Horizon');
      expect(suggestion.year, 2025);
      expect(suggestion.poster, isNull);

      final genre = (await repository.genres()).single;
      expect((genre.id, genre.name), (28, 'Action'));

      final page = await repository.byGenre(
        const Genre(id: 28, name: 'Action'),
        page: 2,
      );
      expect(page.movies.single.id, '5');
      expect(page.hasMore, isFalse);
      expect(requests.map((uri) => uri.queryParameters), [
        {'q': 'orb', 'limit': '8'},
        {},
        {'genre': '28', 'page': '2', 'pageSize': '20'},
      ]);
    });

    test('turns API errors into exceptions', () async {
      await expectLater(
        repository.movie('broken'),
        throwsA(
          isA<MovieApiException>()
              .having((e) => e.status, 'status', 503)
              .having((e) => e.code, 'code', 'SERVICE_UNAVAILABLE'),
        ),
      );
    });
  });
}
