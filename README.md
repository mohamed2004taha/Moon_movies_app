# Moon Movies

A Flutter app for discovering movies, with real data from TMDB.

## What it does

- Browse trending and popular movies
- Search with live suggestions as you type
- Explore movies by genre
- See each movie's details
- Keep favorites and a watchlist, saved on your device

## Project structure

The Flutter app is in `lib`, and a small Dart API server that talks to TMDB is in `server`.

## How to run

1. Copy `server/.env.example` to `server/.env` and add your TMDB token.
2. Start the server: inside `server`, run `dart run bin/server.dart`
3. Run the app:
   ```sh
   flutter run -d chrome --dart-define=MOON_API_URL=http://localhost:8080/v1
   ```

Without `MOON_API_URL` the app shows five sample movies and needs no token. More on the server is in [server/README.md](server/README.md).

## Team

Yahya, Wafaa, Yassin and Mohamed

---

<sub>Movie data from TMDB. This product uses the TMDB API but is not endorsed or certified by TMDB.</sub>
