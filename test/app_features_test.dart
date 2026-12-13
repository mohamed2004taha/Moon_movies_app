import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moon_app/app.dart';
import 'package:moon_app/app_routes.dart';
import 'package:moon_app/models/genre.dart';
import 'package:moon_app/models/movie.dart';
import 'package:moon_app/screens/about_screen.dart';
import 'package:moon_app/services/movie_repository.dart';
import 'package:moon_app/widgets/chips/genre_chip.dart';

/// Serves three pages of one genre, to exercise endless scrolling.
class PagedRepository extends DemoMovieRepository {
  final requestedPages = <int>[];

  @override
  Future<List<Genre>> genres() async => const [
    Genre(id: 1, name: 'Drama'),
    Genre(id: 2, name: 'Comedy'),
  ];

  @override
  Future<MoviePage> byGenre(Genre genre, {int page = 1}) async {
    requestedPages.add(page);
    final base = DemoMovieRepository.movies;
    return (
      movies: [
        for (var i = 0; i < 6; i++)
          Movie(
            id: '${genre.id}-$page-$i',
            title: '${genre.name} $page.$i',
            rating: 7,
            year: '2025',
            runtime: '1h 40m',
            genres: [genre.name],
            overview: 'Overview',
            releaseDate: 'Jan 1, 2025',
            votes: '10',
            poster: base[i % base.length].poster,
          ),
      ],
      hasMore: page < 3,
    );
  }
}

void main() {
  const phones = {'small phone': Size(320, 568), 'phone': Size(390, 844)};

  Future<void> start(
    WidgetTester t, {
    Size size = const Size(390, 844),
    MovieRepository repository = const DemoMovieRepository(),
  }) async {
    await t.binding.setSurfaceSize(size);
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MoonMoviesApp(repository: repository));
    await t.pump();
    await t.ensureVisible(find.text('Get Started'));
    await t.pump();
    await t.tap(find.text('Get Started'));
    await t.pumpAndSettle();
  }

  Future<void> tapTab(WidgetTester t, String label) async {
    await t.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text(label),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('uses named routes and a classic bottom bar', (t) async {
    await start(t);
    final app = t.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.initialRoute, AppRoutes.welcome);
    expect(app.onGenerateRoute, isNotNull);
    final bar = t.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
    expect(bar.type, BottomNavigationBarType.fixed);
    expect(bar.items.map((item) => item.label), [
      'Home',
      'Search',
      'Explore',
      'Watchlist',
    ]);
  });

  testWidgets('the details route takes a movie as its argument', (t) async {
    await start(t);
    final navigator = t.state<NavigatorState>(find.byType(Navigator).first);
    navigator.pushNamed(
      AppRoutes.details,
      arguments: DemoMovieRepository.movies[2],
    );
    await t.pumpAndSettle();
    expect(find.text('Crimson Echo'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
  });

  testWidgets('a poster flies into the details screen', (t) async {
    await start(t);
    final tag = posterTag('trending', DemoMovieRepository.movies[1]);
    expect(find.byWidgetPredicate((w) => w is Hero && w.tag == tag), findsOne);
    await t.tap(find.text('Silent Harbor'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Hero), findsWidgets, reason: 'mid-flight');
    await t.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is Hero && w.tag == tag), findsOne);
  });

  testWidgets('favorites animate and saves are shared across screens', (
    t,
  ) async {
    await start(t);
    await t.tap(find.text('View Details'));
    await t.pumpAndSettle();
    expect(find.byType(AnimatedScale), findsOneWidget);
    await t.tap(find.byTooltip('Add favorite'));
    await t.pumpAndSettle();
    expect(
      t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      greaterThan(1),
    );
    await t.tap(find.text('Add to Watchlist'));
    await t.pumpAndSettle();
    await t.tap(find.text('View'));
    await t.pumpAndSettle();
    expect(find.text('1 saved'), findsOneWidget);
  });

  testWidgets('clearing the watchlist asks first and can be undone', (t) async {
    await start(t);
    await t.tap(find.text('View Details'));
    await t.pumpAndSettle();
    await t.tap(find.text('Add to Watchlist'));
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    await tapTab(t, 'Watchlist');

    await t.tap(find.byTooltip('Clear watchlist'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.text('1 saved'), findsOneWidget);

    await t.tap(find.byTooltip('Clear watchlist'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Clear'));
    await t.pumpAndSettle();
    expect(find.text('0 saved'), findsOneWidget);
    expect(find.text('Your watchlist is empty.'), findsOneWidget);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(find.text('1 saved'), findsOneWidget);
  });

  testWidgets('explore loads a genre grid and the next pages', (t) async {
    final repository = PagedRepository();
    await start(t, repository: repository);
    expect(repository.requestedPages, isEmpty, reason: 'loads on first visit');
    await tapTab(t, 'Explore');

    expect(find.text('Explore by Genre'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Drama 1.0'), findsOneWidget);
    final chip = find.widgetWithText(GenreChip, 'Drama');
    expect(t.widget<GenreChip>(chip).selected, isTrue);
    expect(
      find.descendant(of: chip, matching: find.byType(AnimatedContainer)),
      findsOneWidget,
    );

    await t.drag(find.byType(GridView), const Offset(0, -3000));
    await t.pumpAndSettle();
    await t.drag(find.byType(GridView), const Offset(0, -3000));
    await t.pumpAndSettle();
    expect(repository.requestedPages, [1, 2, 3]);

    await t.tap(find.text('Comedy'));
    await t.pumpAndSettle();
    expect(find.text('Comedy 1.0'), findsOneWidget);
    expect(t.widget<GenreChip>(chip).selected, isFalse);
  });

  testWidgets('the about screen introduces the team', (t) async {
    await start(t);
    await t.tap(find.byTooltip('About'));
    // The avatars glow forever, so pump a fixed time instead of settling.
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    expect(find.text('Our Team'), findsOneWidget);
    for (final name in teamMembers) {
      expect(find.text(name), findsOneWidget);
    }
    expect(teamMembers, ['Yahya', 'Wafaa', 'Yassin', 'Mohamed']);
    expect(find.textContaining('not endorsed or certified by TMDB'), findsOne);
  });

  for (final MapEntry(key: name, value: size) in phones.entries) {
    testWidgets('every page fits a $name', (t) async {
      await start(t, size: size);
      for (final tab in ['Search', 'Explore', 'Watchlist', 'Home']) {
        await tapTab(t, tab);
      }
      await t.tap(find.text('View Details'));
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('About'));
      await t.pump();
      await t.pump(const Duration(seconds: 2));
      expect(t.takeException(), isNull);
    });
  }
}
