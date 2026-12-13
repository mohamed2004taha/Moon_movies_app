import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Thrown when TMDB fails. [status] is TMDB's HTTP status, or null when the
/// request did not reach TMDB.
class TmdbException implements Exception {
  const TmdbException(this.status, this.message);
  final int? status;
  final String message;

  bool get notFound => status == 404;

  @override
  String toString() => 'TmdbException($status): $message';
}

/// Thin client for the TMDB v3 REST API.
class TmdbClient {
  TmdbClient({
    required this.token,
    this.language = 'en-US',
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
    Uri? baseUri,
  }) : _http = client ?? http.Client(),
       _base = baseUri ?? Uri.parse('https://api.themoviedb.org/3/');

  /// Either a v4 read access token (a JWT) or a v3 API key.
  final String token;
  final String language;
  final Duration timeout;
  final http.Client _http;
  final Uri _base;

  static const imageBase = 'https://image.tmdb.org/t/p/';

  /// v4 tokens are JWTs; v3 keys are 32 hex characters.
  bool get _isBearer => token.startsWith('eyJ') || token.length > 40;

  Future<Map<String, dynamic>> get(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    final response = await _send(_uri(path, query));
    if (response.statusCode != 200) {
      throw TmdbException(
        response.statusCode,
        'TMDB returned ${response.statusCode} for $path',
      );
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    if (body is! Map<String, dynamic>) {
      throw const TmdbException(null, 'Unexpected TMDB response');
    }
    return body;
  }

  Uri _uri(String path, Map<String, String> query) => _base
      .resolve(path)
      .replace(
        queryParameters: {
          'language': language,
          ...query,
          if (!_isBearer) 'api_key': token,
        },
      );

  Future<http.Response> _send(Uri uri) async {
    try {
      return await _http
          .get(
            uri,
            headers: {
              'accept': 'application/json',
              if (_isBearer) 'authorization': 'Bearer $token',
            },
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const TmdbException(null, 'TMDB timed out');
    } on Exception catch (error) {
      throw TmdbException(null, 'TMDB unreachable: $error');
    }
  }

  Future<Map<String, dynamic>> trending({int page = 1}) =>
      get('trending/movie/week', {'page': '$page'});

  Future<Map<String, dynamic>> popular({int page = 1}) =>
      get('movie/popular', {'page': '$page'});

  Future<Map<String, dynamic>> search(String query, {int page = 1}) => get(
    'search/movie',
    {'query': query, 'page': '$page', 'include_adult': 'false'},
  );

  Future<Map<String, dynamic>> movie(String id) => get('movie/$id');

  Future<Map<String, dynamic>> genres() => get('genre/movie/list');

  Future<Map<String, dynamic>> byGenre(int genre, {int page = 1}) =>
      get('discover/movie', {
        'with_genres': '$genre',
        'sort_by': 'popularity.desc',
        'include_adult': 'false',
        'page': '$page',
      });

  void close() => _http.close();
}
