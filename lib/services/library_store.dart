import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie.dart';

typedef SavedLibrary = ({List<Movie> watchlist, Set<String> favorites});

/// Keeps the watchlist and favorites between launches.
abstract interface class LibraryStore {
  Future<SavedLibrary> load();
  Future<void> save(SavedLibrary library);
}

/// Keeps nothing. Used by tests and the demo.
class MemoryLibraryStore implements LibraryStore {
  const MemoryLibraryStore();

  @override
  Future<SavedLibrary> load() async =>
      (watchlist: <Movie>[], favorites: <String>{});

  @override
  Future<void> save(SavedLibrary library) async {}
}

/// Saves on the device with shared_preferences (localStorage on the web).
class DeviceLibraryStore implements LibraryStore {
  const DeviceLibraryStore();

  static const _watchlistKey = 'moon.watchlist.v1';
  static const _favoritesKey = 'moon.favorites.v1';

  @override
  Future<SavedLibrary> load() async {
    final prefs = await SharedPreferences.getInstance();
    final watchlist = <Movie>[];
    try {
      final raw = prefs.getString(_watchlistKey);
      if (raw != null) {
        for (final item in jsonDecode(raw) as List) {
          watchlist.add(Movie.fromJson(item as Map<String, dynamic>));
        }
      }
    } on Object {
      // A corrupt entry should not stop the app from opening.
    }
    return (
      watchlist: watchlist,
      favorites: {...?prefs.getStringList(_favoritesKey)},
    );
  }

  @override
  Future<void> save(SavedLibrary library) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _watchlistKey,
      jsonEncode([for (final movie in library.watchlist) movie.toJson()]),
    );
    await prefs.setStringList(_favoritesKey, library.favorites.toList());
  }
}
