import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/genre.dart';
import '../models/movie.dart';
import '../models/suggestion.dart';
import 'movie_repository.dart';

/// Error from the Moon API, carrying its JSON `code` when there is one.
class MovieApiException implements Exception {
  const MovieApiException(this.status, this.code, this.message);
  final int? status;
  final String code;
  final String message;

  @override
  String toString() => 'MovieApiException($status, $code): $message';
}

/// Loads movies from the Moon API server (see `server/`).
class ApiMovieRepository implements MovieRepository {
  ApiMovieRepository(
    String baseUrl, {
    http.Client? client,
    this.pageSize = 40,
    this.timeout = const Duration(seconds: 15),
  }) : _base = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
       _client = client ?? http.Client();

  final Uri _base;
  final http.Client _client;
  final int pageSize;

  static const genrePageSize = 20;
  final Duration timeout;

  @override
  Future<MovieFeed> discover() async {
    final json = await _get('discover');
    return (
      featured: Movie.fromApi(json['featured'] as Map<String, dynamic>),
      trending: _movies(json['trending']),
      popular: _movies(json['popular']),
    );
  }

  @override
  Future<List<Movie>> search(String title) async {
    final query = title.trim();
    return _page({if (query.isNotEmpty) 'q': query});
  }

  @override
  Future<List<Movie>> collection(MovieCollection collection) =>
      _page({'collection': collection.name});

  @override
  Future<Movie> movie(String id) async =>
      Movie.fromApi(await _get('movies/${Uri.encodeComponent(id)}'));

  @override
  Future<List<MovieSuggestion>> suggest(String query) async {
    final json = await _get('suggest', {'q': query.trim(), 'limit': '8'});
    return [
      for (final item in json['items'] as List? ?? const [])
        MovieSuggestion.fromApi(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<List<Genre>> genres() async {
    final json = await _get('genres');
    return [
      for (final item in json['items'] as List? ?? const [])
        Genre.fromApi(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<MoviePage> byGenre(Genre genre, {int page = 1}) async {
    final json = await _get('movies', {
      'genre': '${genre.id}',
      'page': '$page',
      'pageSize': '$genrePageSize',
    });
    final total = (json['total'] as num?)?.toInt() ?? 0;
    return (
      movies: _movies(json['items']),
      hasMore: page * genrePageSize < total,
    );
  }

  Future<List<Movie>> _page(Map<String, String> query) async {
    final json = await _get('movies', {...query, 'pageSize': '$pageSize'});
    return _movies(json['items']);
  }

  static List<Movie> _movies(Object? items) => [
    for (final item in items as List? ?? const [])
      Movie.fromApi(item as Map<String, dynamic>),
  ];

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? query,
  ]) async {
    final uri = _base.resolve(path).replace(queryParameters: query);
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException {
      throw const MovieApiException(
        null,
        'TIMEOUT',
        'The server took too long.',
      );
    } on Exception catch (error) {
      throw MovieApiException(null, 'NETWORK', '$error');
    }
    final Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw MovieApiException(response.statusCode, 'BAD_RESPONSE', 'Not JSON.');
    }
    if (response.statusCode != 200 || body is! Map<String, dynamic>) {
      final error = body is Map ? body : const {};
      throw MovieApiException(
        response.statusCode,
        '${error['code'] ?? 'HTTP_${response.statusCode}'}',
        '${error['message'] ?? 'Request failed.'}',
      );
    }
    return body;
  }
}
