import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import 'library_store.dart';

/// The watchlist and favorites, shared by every screen and saved on change.
class LibraryController extends ChangeNotifier {
  LibraryController(this.store);

  final LibraryStore store;
  final _watchlist = <Movie>[];
  final _favorites = <String>{};

  /// False until saved movies are loaded, so an early save cannot
  /// overwrite them.
  bool _restored = false;
  bool _disposed = false;

  List<Movie> get watchlist => List.unmodifiable(_watchlist);

  bool isSaved(Movie movie) => _watchlist.any((item) => item.id == movie.id);

  bool isFavorite(Movie movie) => _favorites.contains(movie.id);

  Future<void> restore() async {
    final library = await store.load().then<SavedLibrary?>(
      (library) => library,
      onError: (Object _) => null,
    );
    if (_disposed) return;
    final changedBeforeLoad = _watchlist.isNotEmpty || _favorites.isNotEmpty;
    _restored = true;
    for (final movie in library?.watchlist ?? const <Movie>[]) {
      if (!isSaved(movie)) _watchlist.add(movie);
    }
    _favorites.addAll(library?.favorites ?? const {});
    _changed(save: changedBeforeLoad);
  }

  void setSaved(Movie movie, bool saved) {
    _watchlist.removeWhere((item) => item.id == movie.id);
    if (saved) _watchlist.insert(0, movie);
    _changed();
  }

  void setFavorite(Movie movie, bool favorite) {
    if (favorite) {
      _favorites.add(movie.id);
    } else {
      _favorites.remove(movie.id);
    }
    _changed();
  }

  /// Removes [movie] and returns where it was, for undo. -1 if not saved.
  int remove(Movie movie) {
    final index = _watchlist.indexWhere((item) => item.id == movie.id);
    if (index != -1) {
      _watchlist.removeAt(index);
      _changed();
    }
    return index;
  }

  void restoreAt(Movie movie, int index) {
    if (isSaved(movie)) return;
    _watchlist.insert(index.clamp(0, _watchlist.length), movie);
    _changed();
  }

  /// Empties the watchlist and returns what it held, for undo.
  List<Movie> clear() {
    final removed = List.of(_watchlist);
    _watchlist.clear();
    _changed();
    return removed;
  }

  void restoreAll(List<Movie> movies) {
    for (final movie in movies.reversed) {
      if (!isSaved(movie)) _watchlist.insert(0, movie);
    }
    _changed();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _changed({bool save = true}) {
    notifyListeners();
    if (!save || !_restored) return;
    store
        .save((watchlist: List.of(_watchlist), favorites: Set.of(_favorites)))
        .catchError((Object _) {});
  }
}
