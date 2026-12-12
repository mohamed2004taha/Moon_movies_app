# Moon Movies • Backend handoff v0.1

Please review [the OpenAPI contract](moon-api.openapi.json) before implementing. Import the JSON in Postman or Swagger Editor. The server and image URLs in examples are placeholders. The Flutter app currently uses five local demo movies.

## Phase 1 • public catalog

| Request under /v1 | UI | Expected data |
| --- | --- | --- |
| GET /discover | Home | One featured movie and ordered trending and popular arrays |
| GET /movies?page=1&pageSize=20 | Search landing and clear | Paged catalog |
| GET /movies?q=Horizon | Submitted search | Case-insensitive title matches |
| GET /movies?collection=popular | See All | Same order as the popular preview, with paging. Also support trending |
| GET /movies/orbital | Details | Full movie by stable string ID |

Return full movie objects throughout so a card can open immediately. If the featured film is unavailable, select another catalog title. If the entire catalog is unavailable, return 503 for discovery. Use a stable order across pages and break ties by ID. A successful search with no results returns HTTP 200 and an empty items array.

Use real HTTPS image URLs accessible from Flutter Web. Enable CORS for the agreed web origins on the API and images. Keep any provider credentials on the backend. Return JSON errors with code and message. Send the frontend developer the staging base URL, a working movie ID, one sample search and the agreed development and preview origins.

## Flutter mapping

- Map posterUrl to poster and backdropUrl to backdrop. Fall back to the poster if the backdrop is missing and to overview if summary is missing.
- Convert releaseDate (YYYY-MM-DD) to year and display date, runtimeMinutes to a duration, and voteCount to a formatted count. Preserve the date without timezone shifts.
- Map originalLanguage to language. Rating is numeric on a 0–10 scale.
- Replace DemoMovieRepository in lib/services/movie_repository.dart after agreement. Pagination, remote collections and refresh by movie ID will need Flutter changes.

## Phase 2 • only if account sync is agreed

No login flow exists today. Keep favorites and watchlist separate. Decide whether to retain local storage or agree on sign-in and bearer token issuance before enabling /me. Never identify a user by a client-supplied user ID alone.

For each of /me/watchlist and /me/favorites, GET lists the current user's entries. PUT and DELETE on the movie ID change membership. Repeated operations should succeed without duplicates. Undo can re-add the movie with PUT, which makes it newest on the server. Agree on exact ordering if the previous position must be restored. Return 401 without a valid token.

## Acceptance checks

1. A preview item has the same ID and title in discovery, search and details.
2. A missing ID returns 404. A blank q returns 400. Omitting q lists movies.
3. A temporary outage returns 503. Retry succeeds after recovery.
4. If sync is enabled, saving twice yields one entry, removing twice succeeds and another account cannot see the entry.
