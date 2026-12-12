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

## Backend integration

The app uses five sample movies and bundled artwork. Favorites and the watchlist reset when the session ends. No API key is needed for the demo.

- [Repository interface and demo data](lib/services/movie_repository.dart)
- [Movie model](lib/models/movie.dart)
- [Proposed OpenAPI contract](docs/moon-api.openapi.json)
- [Backend implementation notes](docs/backend-brief.md)
- [Frontend handoff and artwork credits](docs/frontend-handoff.md)

The API contract is a draft. The team still needs to agree on the base URL and whether saved movies should sync across devices.