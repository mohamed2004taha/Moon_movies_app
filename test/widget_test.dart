import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moon_app/app.dart';
import 'package:moon_app/models/movie.dart';
import 'package:moon_app/services/library_store.dart';
import 'package:moon_app/services/movie_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RetryRepository extends DemoMovieRepository {
  bool failFeed = true, failSearch = true;
  @override
  Future<MovieFeed> discover() async {
    if (failFeed) {
      failFeed = false;
      throw Exception('offline');
    }
    return super.discover();
  }

  @override
  Future<List<Movie>> search(String title) async {
    if (title.isNotEmpty && failSearch) {
      failSearch = false;
      throw Exception('offline');
    }
    return super.search(title);
  }
}

void main() {
  Future<void> tap(WidgetTester t, Finder target) async {
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester t, {
    MovieRepository repository = const DemoMovieRepository(),
    LibraryStore store = const MemoryLibraryStore(),
    Size size = const Size(390, 844),
  }) async {
    await t.binding.setSurfaceSize(size);
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MoonMoviesApp(repository: repository, store: store));
    // The welcome posters float forever, so settle only after leaving.
    await t.pump();
    await t.ensureVisible(find.text('Get Started'));
    await t.pump();
    await t.tap(find.text('Get Started'));
    await t.pumpAndSettle();
    expect(find.text('Discover Movies'), findsOneWidget);
  }

  testWidgets('Save, view, remove, undo and reopen a favorite', (t) async {
    await start(t);
    await tap(t, find.text('View Details'));
    await tap(t, find.byTooltip('Add favorite'));
    await tap(t, find.text('Add to Watchlist'));
    await tap(t, find.text('View'));
    expect(find.text('1 saved'), findsOneWidget);
    await tap(t, find.byTooltip('Remove Orbital Horizon'));
    expect(find.text('Your watchlist is empty.'), findsOneWidget);
    await tap(t, find.text('Undo'));
    await tap(t, find.text('Orbital Horizon'));
    expect(find.byTooltip('Remove favorite'), findsOneWidget);
    await tap(t, find.text('In Watchlist'));
    await tap(t, find.text('View'));
    expect(find.text('0 saved'), findsOneWidget);
    await tap(t, find.text('Explore Movies'));
    expect(find.text('Discover Movies'), findsOneWidget);
  });

  testWidgets(
    'Search validates, filters, opens a result and clears on a small phone',
    (t) async {
      await start(t, size: const Size(320, 568));
      await tap(t, find.byTooltip('Search movies'));
      final submit = find.widgetWithText(FilledButton, 'Search');
      await tap(t, submit);
      expect(
        find.text('Please enter a movie title to search.'),
        findsOneWidget,
      );
      await t.enterText(find.byType(TextField), 'missing');
      await tap(t, submit);
      expect(find.text('No movies found'), findsOneWidget);
      await t.enterText(find.byType(TextField), ' HARBOR ');
      await tap(t, submit);
      expect(find.text('Orbital Horizon'), findsNothing);
      await tap(t, find.text('Silent Harbor'));
      expect(find.text('Overview'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await tap(t, find.byTooltip('Clear search'));
      expect(find.text('Orbital Horizon'), findsOneWidget);
    },
  );

  testWidgets('Feed and search recover after errors', (t) async {
    await start(t, repository: RetryRepository());
    await tap(t, find.text('Retry'));
    await tap(t, find.text('See All').first);
    expect(find.text('Crimson Echo'), findsOneWidget);
    expect(find.text('Emerald Valley'), findsNothing);
    await t.enterText(find.byType(TextField), 'Emerald');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    expect(find.text('Search failed'), findsOneWidget);
    await tap(t, find.text('Retry'));
    expect(find.text('Emerald Valley'), findsOneWidget);
  });

  testWidgets('Watchlist and favorites survive a restart', (t) async {
    SharedPreferences.setMockInitialValues({});
    await start(t, store: const DeviceLibraryStore());
    await tap(t, find.text('View Details'));
    await tap(t, find.byTooltip('Add favorite'));
    await tap(t, find.text('Add to Watchlist'));

    await t.pumpWidget(const SizedBox());
    await start(t, store: const DeviceLibraryStore());
    await tap(t, find.text('Watchlist'));
    expect(find.text('1 saved'), findsOneWidget);
    await tap(t, find.text('Orbital Horizon'));
    expect(find.byTooltip('Remove favorite'), findsOneWidget);
  });
}
