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

class _Library extends StatefulWidget {
  const _Library(this.repository);
  final MovieRepository repository;
  @override
  State<_Library> createState() => _LibraryState();
}

class _LibraryState extends State<_Library> {
  int tab = 0;
  final saved = <Movie>[];
  final favorites = <String>{};
  final searchKey = GlobalKey<SearchScreenState>();

  void select(int index) {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() => tab = index);
  }

  void remove(Movie movie) {
    final index = saved.indexOf(movie);
    setState(() => saved.removeAt(index));
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Removed from Watchlist'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (mounted && !saved.any((m) => m.id == movie.id)) {
                setState(
                  () => saved.insert(index.clamp(0, saved.length), movie),
                );
              }
            },
          ),
        ),
      );
  }

  void open(Movie movie) {
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ScaffoldMessenger(
          child: MovieDetailsScreen(
            movie: movie,
            saved: saved.any((m) => m.id == movie.id),
            favorite: favorites.contains(movie.id),
            onFavorite: (value) {
              if (value) {
                favorites.add(movie.id);
              } else {
                favorites.remove(movie.id);
              }
            },
            onSave: (value) => setState(() {
              saved.removeWhere((m) => m.id == movie.id);
              if (value) saved.insert(0, movie);
            }),
            viewList: () {
              Navigator.pop(routeContext);
              select(2);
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
        const ['Discover Movies', 'Find Your Next Movie', 'My Watchlist'][tab],
        style: Theme.of(context).textTheme.headlineMedium,
        maxLines: 2,
      ),
      actions: [
        if (tab == 0)
          IconButton(
            tooltip: 'Search movies',
            onPressed: () => select(1),
            icon: const Icon(Icons.search),
          ),
        if (tab == 2)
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
          index: tab,
          children: [
            HomeScreen(
              repository: widget.repository,
              open: open,
              seeAll: (movies) {
                searchKey.currentState?.showCollection(movies);
                select(1);
              },
            ),
            SearchScreen(
              key: searchKey,
              repository: widget.repository,
              open: open,
            ),
            WatchlistScreen(
              movies: saved,
              open: open,
              remove: remove,
              explore: () => select(0),
            ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: select,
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
