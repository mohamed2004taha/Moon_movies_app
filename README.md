# Moon Movies

Flutter movie discovery app with a welcome screen, featured and trending movies, title search, movie details, favorites and a watchlist with undo.

## Run on Chrome

Developed with Flutter 3.50.2 and Dart 3.14.2. From the repository root, run

```sh
flutter pub get
flutter run -d chrome
```

## Checks

```sh
flutter analyze
flutter test
```

## Backend

The [Moon API server](server/README.md) serves real movies from TMDB. Start it, then run the app with its address:

```sh
flutter run -d chrome --dart-define=MOON_API_URL=http://localhost:8080/v1
```

Without `MOON_API_URL` the app uses five sample movies and bundled artwork, and needs no API key. The watchlist and favorites are saved on the device in both modes.

- [Server setup and endpoints](server/README.md)
- [API contract](docs/moon-api.openapi.json)
- [API client](lib/services/api_movie_repository.dart) and [demo data](lib/services/movie_repository.dart)
- [Saved watchlist and favorites](lib/services/library_store.dart)
- [Frontend handoff and artwork credits](docs/frontend-handoff.md)

Syncing saved movies across devices needs sign-in and is not built yet.
