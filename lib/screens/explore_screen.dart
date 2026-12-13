import 'package:material_ui/material_ui.dart';

import '../models/genre.dart';
import '../models/movie.dart';
import '../services/movie_repository.dart';
import '../theme/app_spacing.dart';
import '../widgets/chips/genre_chip.dart';
import '../widgets/movie_grid.dart';
import '../widgets/states/empty_state.dart';
import '../widgets/states/error_state.dart';
import '../widgets/states/loading_state.dart';

/// Browse movies by genre in an endless grid.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    required this.repository,
    required this.active,
    super.key,
  });

  final MovieRepository repository;

  /// Nothing loads until the tab is first shown.
  final bool active;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  Future<List<Genre>>? genres;
  Genre? selected;

  final movies = <Movie>[];
  int page = 0;
  bool hasMore = true;
  bool loading = false;
  Object? error;

  /// Bumped when the genre changes so replies for the old genre are dropped.
  int generation = 0;

  @override
  void initState() {
    super.initState();
    if (widget.active) loadGenres();
  }

  @override
  void didUpdateWidget(ExploreScreen old) {
    super.didUpdateWidget(old);
    if (widget.active && genres == null) loadGenres();
  }

  void loadGenres() {
    setState(() {
      genres = Future.sync(widget.repository.genres);
    });
    genres!.then((list) {
      if (mounted && selected == null && list.isNotEmpty) select(list.first);
    }, onError: (Object _) {});
  }

  void select(Genre genre) {
    setState(() {
      selected = genre;
      generation++;
      movies.clear();
      page = 0;
      hasMore = true;
      loading = false;
      error = null;
    });
    loadNextPage();
  }

  Future<void> refresh() async {
    if (selected != null) select(selected!);
  }

  /// Loads the next page when the grid scrolls near its end, or when a
  /// page is too short to scroll at all.
  bool loadMoreNearEnd(Notification notification) {
    final metrics = switch (notification) {
      ScrollNotification(:final metrics) => metrics,
      ScrollMetricsNotification(:final metrics) => metrics,
      _ => null,
    };
    if (metrics != null && metrics.extentAfter < 600) loadNextPage();
    return false;
  }

  Future<void> loadNextPage() async {
    final genre = selected;
    if (genre == null || loading || !hasMore) return;
    final request = generation;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await widget.repository.byGenre(genre, page: page + 1);
      if (!mounted || request != generation) return;
      setState(() {
        movies.addAll(result.movies);
        page++;
        hasMore = result.hasMore;
        loading = false;
      });
    } on Object catch (failure) {
      if (!mounted || request != generation) return;
      setState(() {
        error = failure;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: genres,
    builder: (context, snapshot) {
      if (genres == null) return const SizedBox.shrink();
      if (snapshot.hasError) {
        return ErrorState(
          title: 'Unable to load genres',
          message: 'Check your internet connection and try again.',
          onRetry: loadGenres,
        );
      }
      if (!snapshot.hasData) {
        return const LoadingState(title: 'Loading genres...');
      }
      return Column(
        children: [
          genreBar(snapshot.requireData),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.surfaceEnter,
              child: KeyedSubtree(
                key: ValueKey((selected?.id, movies.isEmpty, error != null)),
                child: results(),
              ),
            ),
          ),
          if (loading && movies.isNotEmpty) const LinearProgressIndicator(),
        ],
      );
    },
  );

  Widget genreBar(List<Genre> list) => SizedBox(
    height: 56,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) => GenreChip(
        label: list[index].name,
        selected: list[index] == selected,
        onTap: () => select(list[index]),
      ),
    ),
  );

  Widget results() {
    if (movies.isEmpty) {
      if (error != null) {
        return ErrorState(
          title: 'Unable to load movies',
          message: 'Check your internet connection and try again.',
          onRetry: loadNextPage,
        );
      }
      if (loading || hasMore) {
        return const LoadingState(title: 'Loading movies...');
      }
      return const EmptyState(
        title: 'No movies found',
        message: 'Try another genre.',
      );
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: LayoutBuilder(
        builder: (context, box) => NotificationListener(
          onNotification: loadMoreNearEnd,
          child: GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            gridDelegate: movieGridDelegate(context, box.maxWidth - 32),
            itemCount: movies.length + (error != null ? 1 : 0),
            itemBuilder: (context, index) => index < movies.length
                ? MovieCard(movies[index], section: 'explore', showGenre: true)
                : Center(
                    child: TextButton.icon(
                      onPressed: loadNextPage,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
