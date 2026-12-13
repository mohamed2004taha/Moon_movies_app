import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../models/movie.dart';
import '../models/suggestion.dart';
import '../services/movie_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/movie_grid.dart';
import '../widgets/states/empty_state.dart';
import '../widgets/states/error_state.dart';
import '../widgets/states/loading_state.dart';
import '../widgets/suggestion_list.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({required this.repository, super.key});
  final MovieRepository repository;
  @override
  State<SearchScreen> createState() => SearchScreenState();
}

class SearchScreenState extends State<SearchScreen> {
  final input = TextEditingController();
  final focus = FocusNode();
  final scroll = ScrollController();
  String query = '';
  final formKey = GlobalKey<FormState>();
  final fieldKey = GlobalKey<FormFieldState<String>>();
  MovieCollection? collection;
  Future<List<Movie>>? results;

  static const suggestDelay = Duration(milliseconds: 250);
  final suggestionsOverlay = OverlayPortalController();
  final fieldLink = LayerLink();
  double fieldWidth = 0;
  List<MovieSuggestion> suggestions = const [];
  String suggestedFor = '';
  int highlighted = -1;
  Timer? suggestTimer;

  /// Bumped on every request so a slow, older reply cannot replace a newer
  /// one.
  int suggestRequest = 0;

  @override
  void initState() {
    super.initState();
    focus.onKeyEvent = handleKey;
    focus.addListener(() {
      if (!focus.hasFocus) hideSuggestions();
    });
  }

  @override
  void dispose() {
    suggestTimer?.cancel();
    input.dispose();
    focus.dispose();
    scroll.dispose();
    super.dispose();
  }

  void textChanged(String text) {
    // Clear a shown error as soon as the user types again.
    if (fieldKey.currentState?.hasError ?? false) {
      fieldKey.currentState!.validate();
    }
    suggestTimer?.cancel();
    final query = text.trim();
    if (query.isEmpty) {
      hideSuggestions();
      return;
    }
    suggestTimer = Timer(suggestDelay, () => fetchSuggestions(query));
  }

  Future<void> fetchSuggestions(String query) async {
    final request = ++suggestRequest;
    List<MovieSuggestion> found;
    try {
      found = await widget.repository.suggest(query);
    } on Object {
      found = const [];
    }
    if (!mounted || request != suggestRequest) return;
    setState(() {
      suggestions = found;
      suggestedFor = query;
      highlighted = -1;
    });
    if (found.isNotEmpty && focus.hasFocus) {
      suggestionsOverlay.show();
    } else {
      suggestionsOverlay.hide();
    }
  }

  void hideSuggestions() {
    suggestTimer?.cancel();
    suggestRequest++;
    if (suggestionsOverlay.isShowing) suggestionsOverlay.hide();
    if (highlighted != -1 && mounted) setState(() => highlighted = -1);
  }

  KeyEventResult handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !suggestionsOverlay.isShowing) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      hideSuggestions();
      return KeyEventResult.handled;
    }
    final step = switch (key) {
      LogicalKeyboardKey.arrowDown => 1,
      LogicalKeyboardKey.arrowUp => -1,
      _ => 0,
    };
    if (step == 0) return KeyEventResult.ignored;
    setState(() {
      highlighted = (highlighted + step).clamp(-1, suggestions.length - 1);
    });
    return KeyEventResult.handled;
  }

  Future<void> openSuggestion(MovieSuggestion suggestion) async {
    hideSuggestions();
    focus.unfocus();
    try {
      final movie = await widget.repository.movie(suggestion.id);
      if (mounted) await openMovie(context, movie);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this movie.')),
      );
    }
  }

  Widget buildSuggestions(BuildContext context) => CompositedTransformFollower(
    link: fieldLink,
    targetAnchor: Alignment.bottomLeft,
    offset: const Offset(0, 4),
    child: Align(
      alignment: Alignment.topLeft,
      child: TextFieldTapRegion(
        // Fades in each time the list opens.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: AppMotion.stateChange,
          builder: (context, opacity, child) =>
              Opacity(opacity: opacity, child: child),
          child: SizedBox(
            width: fieldWidth,
            child: SuggestionList(
              suggestions: suggestions,
              query: suggestedFor,
              highlighted: highlighted,
              onSelected: openSuggestion,
            ),
          ),
        ),
      ),
    ),
  );

  void showCollection(MovieCollection collection) {
    formKey.currentState?.reset();
    input.clear();
    load('', collection: collection);
  }

  void load(String title, {MovieCollection? collection}) {
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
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
    if (suggestionsOverlay.isShowing && highlighted >= 0) {
      openSuggestion(suggestions[highlighted]);
      return;
    }
    hideSuggestions();
    if (!formKey.currentState!.validate()) {
      focus.requestFocus();
      return;
    }
    focus.unfocus();
    load(input.text.trim());
  }

  static String? validateTitle(String? value) => (value ?? '').trim().isEmpty
      ? 'Please enter a movie title to search.'
      : null;

  @override
  Widget build(BuildContext context) => ListView(
    controller: scroll,
    padding: const EdgeInsets.all(16),
    children: [
      Form(
        key: formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  fieldWidth = box.maxWidth;
                  return OverlayPortal(
                    controller: suggestionsOverlay,
                    overlayChildBuilder: buildSuggestions,
                    child: CompositedTransformTarget(
                      link: fieldLink,
                      child: TextFormField(
                        key: fieldKey,
                        controller: input,
                        focusNode: focus,
                        textInputAction: TextInputAction.search,
                        onFieldSubmitted: (_) => submit(),
                        validator: validateTitle,
                        onChanged: textChanged,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search movies by title...',
                          prefixIcon: const Icon(Icons.search),
                          errorMaxLines: 3,
                          suffixIcon: IconButton(
                            tooltip: 'Clear search',
                            style: IconButton.styleFrom(
                              side: BorderSide.none,
                              backgroundColor: Colors.transparent,
                            ),
                            onPressed: () {
                              formKey.currentState!.reset();
                              input.clear();
                              hideSuggestions();
                              load('');
                              focus.requestFocus();
                            },
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ),
                      ),
                    ),
                  );
                },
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
      ),
      const SizedBox(height: 18),
      FutureBuilder(
        future: results ??= Future.sync(fetch),
        builder: (context, snapshot) => AnimatedSwitcher(
          duration: AppMotion.surfaceEnter,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          child: KeyedSubtree(
            key: ValueKey((
              results,
              snapshot.connectionState,
              snapshot.hasError,
            )),
            child: searchResults(snapshot),
          ),
        ),
      ),
    ],
  );

  Widget searchResults(AsyncSnapshot<List<Movie>> snapshot) {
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
        MovieGrid(movies, section: 'search'),
      ],
    );
  }
}
