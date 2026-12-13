import '../models/genre.dart';
import '../models/movie.dart';
import '../models/suggestion.dart';

enum MovieCollection { trending, popular }

/// One page of a long list. [hasMore] says whether another page exists.
typedef MoviePage = ({List<Movie> movies, bool hasMore});

abstract interface class MovieRepository {
  Future<MovieFeed> discover();

  /// Movies whose title contains [title]. A blank title browses the catalog.
  Future<List<Movie>> search(String title);

  /// The full list behind a Home section's See All.
  Future<List<Movie>> collection(MovieCollection collection);

  Future<Movie> movie(String id);

  /// A few quick matches for the text typed so far.
  Future<List<MovieSuggestion>> suggest(String query);

  Future<List<Genre>> genres();

  /// [page] starts at 1.
  Future<MoviePage> byGenre(Genre genre, {int page = 1});
}

class DemoMovieRepository implements MovieRepository {
  const DemoMovieRepository();
  static const movies = [
    Movie(
      id: 'orbital',
      title: 'Orbital Horizon',
      rating: 8.4,
      year: '2025',
      runtime: '2h 18m',
      genres: ['Sci-Fi', 'Thriller', 'Adventure'],
      releaseDate: 'Nov 14, 2025',
      votes: '4,280',
      poster: 'assets/images/orbital.jpg',
      backdrop: 'assets/images/backdrop.jpg',
      summary: 'A deep-space cartographer uncovers an impossible signal orbiting a distant ringed world, forcing a lone rescue mission beyond charted space.',
      overview: 'When an automated deep-space probe transmits a structured acoustic pattern from the outer rings of Kepler-442, mission commander Elena Vance leads a four-person crew on a one-way orbital intercept. What they find inside the ice rings challenges every assumption about human exploration.',
    ),
    Movie(
      id: 'harbor',
      title: 'Silent Harbor',
      rating: 7.9,
      year: '2024',
      runtime: '1h 52m',
      genres: ['Mystery', 'Drama'],
      releaseDate: 'May 17, 2024',
      votes: '1,820',
      poster: 'assets/images/harbor.jpg',
      overview: 'A fishing boat drifts into port without its crew. The only clue is a recording of a lighthouse bell that stopped ringing twenty years ago.',
    ),
    Movie(
      id: 'crimson',
      title: 'Crimson Echo',
      rating: 8.1,
      year: '2025',
      runtime: '1h 58m',
      genres: ['Drama', 'Mystery'],
      releaseDate: 'Mar 7, 2025',
      votes: '2,391',
      poster: 'assets/images/crimson.jpg',
      overview: 'A photographer returns to the desert to trace her sister’s final journey, guided by a roll of film found in an abandoned motel.',
    ),
    Movie(
      id: 'midnight',
      title: 'Midnight Frequency',
      rating: 8.6,
      year: '2025',
      runtime: '2h 04m',
      genres: ['Thriller', 'Sci-Fi'],
      releaseDate: 'Jun 6, 2025',
      votes: '5,104',
      poster: 'assets/images/midnight.jpg',
      overview: 'A radio host starts receiving calls from tomorrow. Each night she has until midnight to change the story before it becomes the morning news.',
    ),
    Movie(
      id: 'emerald',
      title: 'Emerald Valley',
      rating: 7.8,
      year: '2024',
      runtime: '2h 10m',
      genres: ['Adventure', 'Family'],
      releaseDate: 'Aug 9, 2024',
      votes: '1,450',
      poster: 'assets/images/emerald.jpg',
      overview: 'Two siblings follow their grandfather’s map through a mountain pass to find the village where their family story began.',
    ),
  ];

  @override
  Future<MovieFeed> discover() async => (
    featured: movies.first,
    trending: movies.sublist(1, 4),
    popular: [movies.last, movies.first],
  );

  @override
  Future<List<Movie>> collection(MovieCollection collection) async {
    final feed = await discover();
    return switch (collection) {
      MovieCollection.trending => feed.trending,
      MovieCollection.popular => feed.popular,
    };
  }

  @override
  Future<Movie> movie(String id) async => movies.firstWhere(
    (movie) => movie.id == id,
    orElse: () => throw StateError('No demo movie has the ID "$id".'),
  );

  @override
  Future<List<MovieSuggestion>> suggest(String query) async => [
    for (final movie in rankByTitle(movies, query, (movie) => movie.title))
      MovieSuggestion(
        id: movie.id,
        title: movie.title,
        rating: movie.rating,
        year: int.tryParse(movie.year),
        poster: movie.poster,
      ),
  ];

  @override
  Future<List<Genre>> genres() async {
    final names = {for (final movie in movies) ...movie.genres};
    return [
      for (final (index, name) in names.indexed)
        Genre(id: index + 1, name: name),
    ];
  }

  @override
  Future<MoviePage> byGenre(Genre genre, {int page = 1}) async => (
    movies: page == 1
        ? movies.where((movie) => movie.genres.contains(genre.name)).toList()
        : <Movie>[],
    hasMore: false,
  );

  @override
  Future<List<Movie>> search(String title) async {
    final query = title.trim().toLowerCase();
    return movies
        .where((movie) => movie.title.toLowerCase().contains(query))
        .toList();
  }
}
