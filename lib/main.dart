import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/api_movie_repository.dart';
import 'services/library_store.dart';
import 'services/movie_repository.dart';

/// Base URL of the Moon API, for example http://localhost:8080/v1.
/// Pass it with --dart-define=MOON_API_URL=... . Without it the app shows
/// the bundled demo movies.
const apiUrl = String.fromEnvironment('MOON_API_URL');

void main() {
  runApp(
    MoonMoviesApp(
      repository: apiUrl.isEmpty
          ? const DemoMovieRepository()
          : ApiMovieRepository(apiUrl),
      store: const DeviceLibraryStore(),
    ),
  );
}
