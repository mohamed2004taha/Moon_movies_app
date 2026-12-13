import 'package:material_ui/material_ui.dart';

import 'models/movie.dart';
import 'screens/home_screen.dart';
import 'screens/movie_details_screen.dart';
import 'screens/search_screen.dart';
import 'screens/watchlist_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/library_store.dart';
import 'services/movie_repository.dart';
import 'theme/app_assets.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class MoonMoviesApp extends StatelessWidget {
  const MoonMoviesApp({
    this.repository = const DemoMovieRepository(),
    this.store = const MemoryLibraryStore(),
    super.key,
  });

  final MovieRepository repository;
  final LibraryStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Moon Movies',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: Builder(
      builder: (context) => WelcomeScreen(
        onStart: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => _Library(repository, store)),
        ),
      ),
    ),
  );
}

enum _Tab {
  home('Discover Movies'),
  search('Find Your Next Movie'),
  watchlist('My Watchlist');

  const _Tab(this.title);
  final String title;
}

class _Library extends StatefulWidget {
  const _Library(this.repository, this.store);
  final MovieRepository repository;
  final LibraryStore store;

  @override
  State<_Library> createState() => _LibraryState();
}

class _LibraryState extends State<_Library> {
  var currentTab = _Tab.home;
  final saved = <Movie>[];
  final favorites = <String>{};
  final searchKey = GlobalKey<SearchScreenState>();

  /// False until saved movies are loaded, so an early save cannot
  /// overwrite them.
  var restored = false;

  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    final library = await widget.store.load().then<SavedLibrary?>(
      (library) => library,
      onError: (Object _) => null,
    );
    if (!mounted) return;
    final changedBeforeLoad = saved.isNotEmpty || favorites.isNotEmpty;
    setState(() {
      restored = true;
      for (final movie in library?.watchlist ?? const <Movie>[]) {
        if (!isSaved(movie)) saved.add(movie);
      }
      favorites.addAll(library?.favorites ?? const {});
    });
    if (changedBeforeLoad) persist();
  }

  void persist() {
    if (!restored) return;
    widget.store
        .save((watchlist: List.of(saved), favorites: Set.of(favorites)))
        .catchError((Object _) {});
  }

  void selectTab(_Tab tab) {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() => currentTab = tab);
  }

  bool isSaved(Movie movie) => saved.any((item) => item.id == movie.id);

  void updateWatchlist(Movie movie, bool shouldSave) {
    setState(() {
      saved.removeWhere((item) => item.id == movie.id);
      if (shouldSave) saved.insert(0, movie);
    });
    persist();
  }

  void updateFavorite(String id, bool isFavorite) {
    if (isFavorite) {
      favorites.add(id);
    } else {
      favorites.remove(id);
    }
    persist();
  }

  void removeFromWatchlist(Movie movie) {
    final index = saved.indexWhere((item) => item.id == movie.id);
    if (index == -1) return;

    setState(() => saved.removeAt(index));
    persist();
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Removed from Watchlist'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (mounted && !isSaved(movie)) {
                setState(
                  () => saved.insert(index.clamp(0, saved.length), movie),
                );
                persist();
              }
            },
          ),
        ),
      );
  }

  void openDetails(Movie movie) {
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ScaffoldMessenger(
          child: MovieDetailsScreen(
            movie: movie,
            saved: isSaved(movie),
            favorite: favorites.contains(movie.id),
            onFavorite: (value) => updateFavorite(movie.id, value),
            onSave: (value) => updateWatchlist(movie, value),
            viewList: () {
              Navigator.pop(routeContext);
              selectTab(_Tab.watchlist);
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 72,
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Image.asset(AppAssets.emblem),
      ),
      title: Text(
        currentTab.title,
        style: Theme.of(context).textTheme.headlineMedium,
        maxLines: 2,
      ),
      actions: [
        if (currentTab == _Tab.home)
          IconButton(
            tooltip: 'Search movies',
            onPressed: () => selectTab(_Tab.search),
            icon: const Icon(Icons.search),
          ),
        if (currentTab == _Tab.watchlist)
          Text(
            '${saved.length} saved',
            style: const TextStyle(color: AppColors.cyan),
          ),
        const SizedBox(width: 16),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(),
      ),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: IndexedStack(
          sizing: StackFit.expand,
          index: currentTab.index,
          children: [
            HomeScreen(
              repository: widget.repository,
              open: openDetails,
              seeAll: (collection) {
                searchKey.currentState?.showCollection(collection);
                selectTab(_Tab.search);
              },
            ),
            SearchScreen(
              key: searchKey,
              repository: widget.repository,
              open: openDetails,
            ),
            WatchlistScreen(
              movies: saved,
              open: openDetails,
              remove: removeFromWatchlist,
              explore: () => selectTab(_Tab.home),
            ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: currentTab.index,
      onDestinationSelected: (index) => selectTab(_Tab.values[index]),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
        NavigationDestination(
          icon: Icon(Icons.bookmark_outline),
          selectedIcon: Icon(Icons.bookmark),
          label: 'Watchlist',
        ),
      ],
    ),
  );
}
