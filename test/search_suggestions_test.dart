import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moon_app/app.dart';
import 'package:moon_app/models/suggestion.dart';
import 'package:moon_app/screens/search_screen.dart';
import 'package:moon_app/services/movie_repository.dart';
import 'package:moon_app/widgets/suggestion_list.dart';

/// Answers each suggestion request only when the test completes it.
class SlowRepository extends DemoMovieRepository {
  final pending = <String, Completer<List<MovieSuggestion>>>{};

  @override
  Future<List<MovieSuggestion>> suggest(String query) =>
      (pending[query] = Completer()).future;
}

void main() {
  Finder inSuggestions(String text) => find.descendant(
    of: find.byType(SuggestionList),
    matching: find.text(text),
  );

  Future<void> openSearch(
    WidgetTester t, {
    MovieRepository repository = const DemoMovieRepository(),
  }) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MoonMoviesApp(repository: repository));
    await t.pump();
    await t.ensureVisible(find.text('Get Started'));
    await t.pump();
    await t.tap(find.text('Get Started'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Search movies'));
    await t.pumpAndSettle();
  }

  Future<void> type(WidgetTester t, String text) async {
    await t.enterText(find.byType(TextField), text);
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
  }

  testWidgets('suggests while typing and opens the tapped movie', (t) async {
    await openSearch(t);
    await type(t, 'harb');
    expect(inSuggestions('Silent Harbor'), findsOneWidget);
    expect(inSuggestions('Orbital Horizon'), findsNothing);
    await t.tap(inSuggestions('Silent Harbor'));
    await t.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
    expect(find.byType(SuggestionList), findsNothing);
  });

  testWidgets('arrow keys and enter pick a suggestion, escape closes', (
    t,
  ) async {
    await openSearch(t);
    await type(t, 'e');
    expect(find.byType(SuggestionList), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.byType(SuggestionList), findsNothing);

    await type(t, 'em');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Emerald Valley'), findsWidgets);
  });

  testWidgets('enter without a highlighted suggestion runs the search', (
    t,
  ) async {
    await openSearch(t);
    await type(t, 'midnight');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    expect(find.byType(SuggestionList), findsNothing);
    expect(find.textContaining('Showing 1 result'), findsOneWidget);
  });

  testWidgets('an older reply cannot replace a newer one', (t) async {
    final repository = SlowRepository();
    await openSearch(t, repository: repository);
    await t.enterText(find.byType(TextField), 'o');
    await t.pump(const Duration(milliseconds: 300));
    await t.enterText(find.byType(TextField), 'or');
    await t.pump(const Duration(milliseconds: 300));

    repository.pending['or']!.complete(const [
      MovieSuggestion(id: 'orbital', title: 'Orbital Horizon', rating: 8),
    ]);
    await t.pumpAndSettle();
    repository.pending['o']!.complete(const [
      MovieSuggestion(id: 'harbor', title: 'Silent Harbor', rating: 7),
    ]);
    await t.pumpAndSettle();
    expect(inSuggestions('Orbital Horizon'), findsOneWidget);
    expect(inSuggestions('Silent Harbor'), findsNothing);
  });

  testWidgets('the search form validates and clears its error', (t) async {
    await openSearch(t);
    expect(find.byType(Form), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    const message = 'Please enter a movie title to search.';
    await t.enterText(find.byType(TextField), '   ');
    await t.tap(find.widgetWithText(FilledButton, 'Search'));
    await t.pumpAndSettle();
    expect(find.text(message), findsOneWidget);
    await t.enterText(find.byType(TextField), 'h');
    await t.pumpAndSettle();
    expect(find.text(message), findsNothing);
  });

  test('the title validator rejects blank input only', () {
    expect(SearchScreenState.validateTitle(null), isNotNull);
    expect(SearchScreenState.validateTitle('  '), isNotNull);
    expect(SearchScreenState.validateTitle(' dune '), isNull);
  });

  test('highlights the matched part of a title', () {
    final span = highlightMatch('Silent Harbor', 'HAR');
    expect(
      [for (final child in span.children!) (child as TextSpan).text],
      ['Silent ', 'Har', 'bor'],
    );
    expect(highlightMatch('Silent Harbor', 'zzz').text, 'Silent Harbor');
  });

  test('ranks exact and prefix matches first', () {
    final titles = ['The Nova', 'Nova Station', 'Nova', 'Supernova', 'Other'];
    expect(rankByTitle(titles, ' nova ', (title) => title), [
      'Nova',
      'Nova Station',
      'The Nova',
      'Supernova',
    ]);
  });
}
