import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../services/movie_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/movie_grid.dart';
import '../widgets/states/empty_state.dart';
import '../widgets/states/error_state.dart';
import '../widgets/states/loading_state.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({required this.repository, required this.open, super.key});
  final MovieRepository repository;
  final ValueChanged<Movie> open;
  @override
  State<SearchScreen> createState() => SearchScreenState();
}

class SearchScreenState extends State<SearchScreen> {
  final input = TextEditingController();
  final focus = FocusNode();
  final scroll = ScrollController();
  String query = '';
  bool invalid = false;
  MovieCollection? collection;
  Future<List<Movie>>? results;

  @override
  void dispose() {
    input.dispose();
    focus.dispose();
    scroll.dispose();
    super.dispose();
  }

  void showCollection(MovieCollection collection) {
    input.clear();
    load('', collection: collection);
  }

  void load(String title, {MovieCollection? collection}) {
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      invalid = false;
      query = title;
      this.collection = collection;
      results = null;
    });
  }

  Future<List<Movie>> fetch() => switch (collection) {
    final collection? => widget.repository.collection(collection),
    null => widget.repository.search(query),
  };

  void submit() {
    final title = input.text.trim();
    if (title.isEmpty) {
      setState(() => invalid = true);
      focus.requestFocus();
      return;
    }
    focus.unfocus();
    load(title);
  }

  @override
  Widget build(BuildContext context) => ListView(
    controller: scroll,
    padding: const EdgeInsets.all(16),
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: input,
              focusNode: focus,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => submit(),
              onChanged: (_) {
                if (invalid) setState(() => invalid = false);
              },
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search movies by title...',
                prefixIcon: const Icon(Icons.search),
                errorText: invalid
                    ? 'Please enter a movie title to search.'
                    : null,
                errorMaxLines: 3,
                suffixIcon: IconButton(
                  tooltip: 'Clear search',
                  style: IconButton.styleFrom(
                    side: BorderSide.none,
                    backgroundColor: Colors.transparent,
                  ),
                  onPressed: () {
                    input.clear();
                    load('');
                    focus.requestFocus();
                  },
                  icon: const Icon(Icons.close, size: 18),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: submit,
            child: const Text('Search'),
          ),
        ],
      ),
      const SizedBox(height: 18),
      FutureBuilder(
        future: results ??= Future.sync(fetch),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingState(title: 'Searching movies...');
          }
          if (snapshot.hasError) {
            return ErrorState(
              title: 'Search failed',
              message: 'Could not reach the movie database.',
              icon: Icons.wifi_off,
              onRetry: () => load(query, collection: collection),
            );
          }
          final movies = snapshot.requireData;
          if (movies.isEmpty) {
            return const EmptyState(
              title: 'No movies found',
              message: 'Try searching with a different movie title or check your spelling.',
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text:
                          'Showing ${movies.length} ${movies.length == 1 ? "result" : "results"}',
                    ),
                    if (query.isNotEmpty) ...[
                      const TextSpan(text: ' for '),
                      TextSpan(
                        text: '"$query"',
                        style: const TextStyle(color: AppColors.cyan),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              MovieGrid(movies, widget.open),
            ],
          );
        },
      ),
    ],
  );
}
