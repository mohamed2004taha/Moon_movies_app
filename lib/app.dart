import 'package:material_ui/material_ui.dart';

import 'models/movie.dart';
import 'screens/home_screen.dart';
import 'screens/movie_details_screen.dart';
import 'screens/search_screen.dart';
import 'screens/watchlist_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/movie_repository.dart';
import 'theme/app_assets.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class MoonMoviesApp extends StatelessWidget {
  const MoonMoviesApp({
    this.repository = const DemoMovieRepository(),
    super.key,
  });

  final MovieRepository repository;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Moon Movies',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: Builder(
      builder: (context) => WelcomeScreen(
        onStart: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => _Library(repository)),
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
  const _Library(this.repository);
  final MovieRepository repository;

  @override
  State<_Library> createState() => _LibraryState();
}

class _LibraryState extends State<_Library> {
  var currentTab = _Tab.home;
  final saved = <Movie>[];
  final favorites = <String>{};
  final searchKey = GlobalKey<SearchScreenState>();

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
  }

  void updateFavorite(String id, bool isFavorite) {
    if (isFavorite) {
      favorites.add(id);
    } else {
      favorites.remove(id);
    }
  }

  void removeFromWatchlist(Movie movie) {
    final index = saved.indexWhere((item) => item.id == movie.id);
    if (index == -1) return;

    setState(() => saved.removeAt(index));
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
              seeAll: (movies) {
                searchKey.currentState?.showCollection(movies);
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
