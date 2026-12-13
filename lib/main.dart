import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/api_movie_repository.dart';
import 'services/library_store.dart';
import 'services/movie_repository.dart';

// e.g. --dart-define=MOON_API_URL=http://localhost:8080/v1
// Empty = demo movies.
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
