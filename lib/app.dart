import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';
import 'models/movie.dart';
import 'screens/about_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/movie_details_screen.dart';
import 'screens/search_screen.dart';
import 'screens/watchlist_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/library_controller.dart';
import 'services/library_store.dart';
import 'services/movie_repository.dart';
import 'theme/app_assets.dart';
import 'theme/app_colors.dart';
import 'theme/app_spacing.dart';
import 'theme/app_theme.dart';

class MoonMoviesApp extends StatefulWidget {
  const MoonMoviesApp({
    this.repository = const DemoMovieRepository(),
    this.store = const MemoryLibraryStore(),
    super.key,
  });

  final MovieRepository repository;
  final LibraryStore store;

  @override
  State<MoonMoviesApp> createState() => _MoonMoviesAppState();
}

class _MoonMoviesAppState extends State<MoonMoviesApp> {
  late final library = LibraryController(widget.store)..restore();

  @override
  void dispose() {
    library.dispose();
    super.dispose();
  }

  Route<void>? onGenerateRoute(RouteSettings settings) {
    final Widget? page = switch (settings.name) {
      AppRoutes.welcome => WelcomeScreen(
        onStart: (context) =>
            Navigator.pushReplacementNamed(context, AppRoutes.library),
      ),
      AppRoutes.library => _LibraryShell(widget.repository, library),
      AppRoutes.details => switch (settings.arguments) {
        DetailsArguments(:final movie, :final heroTag) => MovieDetailsScreen(
          movie: movie,
          library: library,
          heroTag: heroTag,
        ),
        final Movie movie => MovieDetailsScreen(movie: movie, library: library),
        _ => null,
      },
      AppRoutes.about => const AboutScreen(),
      _ => null,
    };
    if (page == null) return null;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => settings.name == AppRoutes.details
          ? ScaffoldMessenger(child: page)
          : page,
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Moon Movies',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    initialRoute: AppRoutes.welcome,
    onGenerateRoute: onGenerateRoute,
  );
}

enum _Tab {
  home('Discover Movies', 'Home', Icons.home_outlined, Icons.home),
  search('Find Your Next Movie', 'Search', Icons.search, Icons.search),
  explore('Explore by Genre', 'Explore', Icons.explore_outlined, Icons.explore),
  watchlist(
    'My Watchlist',
    'Watchlist',
    Icons.bookmark_outline,
    Icons.bookmark,
  );

  const _Tab(this.title, this.label, this.icon, this.selectedIcon);
  final String title, label;
  final IconData icon, selectedIcon;
}

class _LibraryShell extends StatefulWidget {
  const _LibraryShell(this.repository, this.library);
  final MovieRepository repository;
  final LibraryController library;

  @override
  State<_LibraryShell> createState() => _LibraryShellState();
}

class _LibraryShellState extends State<_LibraryShell> {
  var currentTab = _Tab.home;
  final searchKey = GlobalKey<SearchScreenState>();

  LibraryController get library => widget.library;

  void selectTab(_Tab tab) {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() => currentTab = tab);
  }

  void removeFromWatchlist(Movie movie) {
    final index = library.remove(movie);
    if (index == -1) return;
    showUndo('Removed from Watchlist', () => library.restoreAt(movie, index));
  }

  Future<void> confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear watchlist?'),
        content: Text(
          'This removes all ${library.watchlist.length} saved movies.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final removed = library.clear();
    showUndo('Watchlist cleared', () => library.restoreAll(removed));
  }

  void showUndo(String message, VoidCallback undo) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (mounted) undo();
            },
          ),
        ),
      );
  }

  List<Widget> actions() => [
    if (currentTab == _Tab.home)
      IconButton(
        tooltip: 'Search movies',
        onPressed: () => selectTab(_Tab.search),
        icon: const Icon(Icons.search),
      ),
    if (currentTab == _Tab.watchlist) ...[
      Center(
        child: Text(
          '${library.watchlist.length} saved',
          style: const TextStyle(color: AppColors.cyan),
        ),
      ),
      if (library.watchlist.isNotEmpty)
        IconButton(
          tooltip: 'Clear watchlist',
          onPressed: confirmClear,
          icon: const Icon(Icons.delete_sweep_outlined),
        ),
    ],
    IconButton(
      tooltip: 'About',
      onPressed: () => Navigator.pushNamed(context, AppRoutes.about),
      icon: const Icon(Icons.info_outline),
    ),
    const SizedBox(width: 8),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) => Scaffold(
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
        actions: actions(),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: NotificationListener<ShowWatchlistNotification>(
        onNotification: (_) {
          selectTab(_Tab.watchlist);
          return true;
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: IndexedStack(
              sizing: StackFit.expand,
              index: currentTab.index,
              children: [
                for (final (index, page) in [
                  HomeScreen(
                    repository: widget.repository,
                    seeAll: (collection) {
                      searchKey.currentState?.showCollection(collection);
                      selectTab(_Tab.search);
                    },
                  ),
                  SearchScreen(key: searchKey, repository: widget.repository),
                  ExploreScreen(
                    repository: widget.repository,
                    active: currentTab == _Tab.explore,
                  ),
                  WatchlistScreen(
                    movies: library.watchlist,
                    remove: removeFromWatchlist,
                    explore: () => selectTab(_Tab.home),
                  ),
                ].indexed)
                  _TabPage(selected: index == currentTab.index, child: page),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentTab.index,
        onTap: (index) => selectTab(_Tab.values[index]),
        items: [
          for (final tab in _Tab.values)
            BottomNavigationBarItem(
              icon: Icon(tab.icon),
              activeIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    ),
  );
}

// Fades and lifts the tab in when it's selected. Pages stay alive in the
// IndexedStack, so scroll position and search text are kept.
class _TabPage extends StatelessWidget {
  const _TabPage({required this.selected, required this.child});
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: selected ? 1 : 0,
    duration: AppMotion.surfaceEnter,
    curve: Curves.easeOut,
    child: AnimatedSlide(
      offset: selected ? Offset.zero : const Offset(0, 0.02),
      duration: AppMotion.surfaceEnter,
      curve: Curves.easeOut,
      child: child,
    ),
  );
}
