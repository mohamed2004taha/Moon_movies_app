import 'package:material_ui/material_ui.dart';

import 'models/movie.dart';

abstract final class AppRoutes {
  static const welcome = '/';
  static const library = '/library';
  static const details = '/details';
  static const about = '/about';
}

/// What the details route needs. [heroTag] links the poster that was tapped
/// to the details poster.
class DetailsArguments {
  const DetailsArguments(this.movie, {this.heroTag});
  final Movie movie;
  final String? heroTag;
}

/// Returned by the details route when the user taps View on its SnackBar.
const viewWatchlistResult = 'view-watchlist';

/// Asks the library screen to show the watchlist tab.
class ShowWatchlistNotification extends Notification {}

/// A unique Hero tag for [movie] shown in [section].
String posterTag(String section, Movie movie) => 'poster-$section-${movie.id}';

/// Opens the details route for [movie], then shows the watchlist if the user
/// asked for it there.
Future<void> openMovie(
  BuildContext context,
  Movie movie, {
  String? heroTag,
}) async {
  ScaffoldMessenger.of(context).clearSnackBars();
  final result = await Navigator.pushNamed(
    context,
    AppRoutes.details,
    arguments: DetailsArguments(movie, heroTag: heroTag),
  );
  if (result == viewWatchlistResult && context.mounted) {
    ShowWatchlistNotification().dispatch(context);
  }
}
