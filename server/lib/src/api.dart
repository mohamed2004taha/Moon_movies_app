import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'catalog.dart';

/// Builds the HTTP handler for the /v1 contract.
Handler buildHandler(
  Catalog catalog, {
  List<String> allowedOrigins = const ['*'],
}) {
  final router = Router(notFoundHandler: (_) => _error(_routeNotFound))
    ..get('/healthz', (Request _) => _json({'status': 'ok'}))
    ..get('/v1/discover', (Request _) async => _json(await catalog.discover()))
    ..get('/v1/suggest', (Request request) async {
      final params = request.url.queryParameters;
      final query = _query(params['q']);
      if (query == null) throw _invalidQuery('Enter at least one character.');
      return _json(
        await catalog.suggest(
          query,
          limit: _int(params['limit'], 'limit', 8, 1, 20),
        ),
      );
    })
    ..get('/v1/genres', (Request _) async => _json(await catalog.genres()))
    ..get('/v1/movies', (Request request) async {
      final params = request.url.queryParameters;
      final query = _query(params['q']);
      final collection = _collection(params['collection']);
      final genre = params.containsKey('genre')
          ? _int(params['genre'], 'genre', 0, 1, 99999999)
          : null;
      if (genre != null && (query != null || collection != null)) {
        throw const ApiException(
          400,
          'INVALID_GENRE',
          'genre cannot be combined with q or collection.',
        );
      }
      return _json(
        await catalog.list(
          query: query,
          collection: collection,
          genre: genre,
          page: _int(params['page'], 'page', 1, 1, Catalog.tmdbMaxPages),
          pageSize: _int(params['pageSize'], 'pageSize', 20, 1, 50),
        ),
      );
    })
    ..get(
      '/v1/movies/<movieId>',
      (Request _, String movieId) async => _json(await catalog.movie(movieId)),
    );

  return const Pipeline()
      .addMiddleware(_gzip)
      .addMiddleware(_cors(allowedOrigins))
      .addMiddleware(_errors)
      .addHandler(router.call);
}

const _routeNotFound = ApiException(404, 'NOT_FOUND', 'No such endpoint.');

String? _query(String? raw) {
  if (raw == null) return null;
  final value = raw.trim();
  if (value.isEmpty) throw _invalidQuery('Enter a movie title or omit q.');
  if (value.length > _maxQueryLength) {
    throw _invalidQuery('q must be at most $_maxQueryLength characters.');
  }
  return value;
}

const _maxQueryLength = 100;

ApiException _invalidQuery(String message) =>
    ApiException(400, 'INVALID_QUERY', message);

Collection? _collection(String? raw) {
  if (raw == null) return null;
  for (final value in Collection.values) {
    if (value.name == raw) return value;
  }
  throw const ApiException(
    400,
    'INVALID_COLLECTION',
    'collection must be trending or popular.',
  );
}

int _int(String? raw, String name, int fallback, int min, int max) {
  if (raw == null) return fallback;
  final value = int.tryParse(raw);
  if (value == null || value < min || value > max) {
    throw ApiException(
      400,
      'INVALID_${name.toUpperCase()}',
      '$name must be a whole number from $min to $max.',
    );
  }
  return value;
}

Response _json(Object body, {int status = 200}) => Response(
  status,
  body: jsonEncode(body),
  headers: {
    HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8',
    if (status == 200) HttpHeaders.cacheControlHeader: 'public, max-age=300',
  },
);

Response _error(ApiException error) =>
    _json(error.toJson(), status: error.status);

Handler _errors(Handler inner) => (request) async {
  try {
    return await inner(request);
  } on ApiException catch (error) {
    return _error(error);
  } catch (error, stack) {
    stderr.writeln('Unhandled error for ${request.url}: $error\n$stack');
    return _error(
      const ApiException(500, 'INTERNAL_ERROR', 'Something went wrong.'),
    );
  }
};

Middleware _cors(List<String> allowed) =>
    (inner) => (request) async {
      final origin = request.headers['origin'];
      final headers = <String, String>{
        if (origin != null &&
            (allowed.contains('*') || allowed.contains(origin))) ...{
          'access-control-allow-origin': allowed.contains('*') ? '*' : origin,
          'access-control-allow-methods': 'GET, OPTIONS',
          'access-control-allow-headers': 'accept, content-type, authorization',
          'access-control-max-age': '86400',
          if (!allowed.contains('*')) 'vary': 'Origin',
        },
      };
      if (request.method == 'OPTIONS') return Response(204, headers: headers);
      final response = await inner(request);
      return response.change(headers: headers);
    };

/// Compresses JSON bodies for clients that accept gzip.
Handler _gzip(Handler inner) => (request) async {
  final response = await inner(request);
  final accepts = request.headers['accept-encoding'] ?? '';
  if (!accepts.contains('gzip') || response.mimeType != 'application/json') {
    return response;
  }
  final body = gzip.encode(
    await response.read().expand((chunk) => chunk).toList(),
  );
  return response.change(
    body: body,
    headers: {
      'content-encoding': 'gzip',
      'content-length': '${body.length}',
      'vary': [?response.headers['vary'], 'Accept-Encoding'].join(', '),
    },
  );
};
