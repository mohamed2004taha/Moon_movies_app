# Moon API server

Dart server for the Moon Movies app. It implements the catalog in [the OpenAPI contract](../docs/moon-api.openapi.json) using [TMDB](https://developer.themoviedb.org/docs/getting-started) and keeps the TMDB key on the server.

| Endpoint | What it returns |
| --- | --- |
| `GET /v1/discover` | A featured movie (first trending title with a backdrop), 10 trending and 10 popular movies |
| `GET /v1/movies` | Popular movies, paged with `page` and `pageSize` (1 to 50, default 20) |
| `GET /v1/movies?q=dune` | Title search |
| `GET /v1/movies?collection=trending` | The full trending or popular list. Add `q` to filter it by title |
| `GET /v1/movies/{id}` | One movie by TMDB ID |
| `GET /healthz` | `{"status":"ok"}` |

Every list returns full movie objects. Errors are JSON `{code, message}`: 400 for a bad parameter, 404 for an unknown movie, 503 when TMDB is down or the key is wrong.

## Run it

1. Get a TMDB key: sign in at themoviedb.org, open Settings > API and copy the **API Read Access Token**.
2. In this folder, copy `.env.example` to `.env` and set `TMDB_TOKEN`. `.env` is ignored by git, so the key is never committed.
3. Start the server:

```sh
cd server
dart pub get
dart run bin/server.dart
```

4. In another terminal, run the app against it from the repository root:

```sh
flutter run -d chrome --dart-define=MOON_API_URL=http://localhost:8080/v1
```

Without `MOON_API_URL` the app shows the five bundled demo movies.

## Settings

| Variable | Default | Meaning |
| --- | --- | --- |
| `TMDB_TOKEN` | required | TMDB read access token (v4) or API key (v3) |
| `PORT` | `8080` | Listening port |
| `ALLOWED_ORIGINS` | `*` | Comma-separated web origins allowed by CORS |
| `TMDB_LANGUAGE` | `en-US` | Language for titles and overviews, for example `ar-EG` |

## Deploy

The Dockerfile builds a small native image. Any container host works (Render, Fly.io, Google Cloud Run). Set `TMDB_TOKEN` as a secret in the host's settings, not in the image, and set `ALLOWED_ORIGINS` to the app's web address.

```sh
docker build -t moon-api server
docker run -p 8080:8080 -e TMDB_TOKEN=... moon-api
```

## Notes

- TMDB lists have no runtime or genres, so the server loads each movie's details and caches them for 6 hours. Lists are cached for 10 minutes.
- Movies without a poster are left out of lists, so a page can hold a few fewer items than `pageSize`.
- `releaseDate` and `runtimeMinutes` are null when TMDB does not have them yet.

## Tests

```sh
dart test
```

The tests use a fake TMDB, so they need no key or network.

## TMDB attribution

TMDB's terms ask apps to credit them. Keep this line in the app's About screen or store listing: "This product uses the TMDB API but is not endorsed or certified by TMDB."
