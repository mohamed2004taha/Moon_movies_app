import 'dart:async';
import 'dart:io';

import 'package:moon_server/moon_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

Future<void> main() async {
  final Config config;
  try {
    config = Config.load();
  } on StateError catch (error) {
    stderr.writeln(error.message);
    exit(64);
  }

  final catalog = Catalog(
    TmdbClient(token: config.tmdbToken, language: config.language),
  );
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(buildHandler(catalog, allowedOrigins: config.allowedOrigins));

  final server = await io.serve(handler, InternetAddress.anyIPv4, config.port);
  // Fill the cache so the first visitor does not wait on TMDB.
  unawaited(catalog.discover().then<void>((_) {}, onError: (Object _) {}));
  stdout.writeln('Moon API listening on http://localhost:${server.port}/v1');

  ProcessSignal.sigint.watch().listen((_) async {
    await server.close();
    catalog.tmdb.close();
    exit(0);
  });
}
