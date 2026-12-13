import 'package:material_ui/material_ui.dart';

import 'models/movie.dart';

abstract final class AppRoutes {
  static const welcome = '/';
  static const library = '/library';
  static const details = '/details';
  static const about = '/about';
}

class DetailsArguments {
  const DetailsArguments(this.movie, {this.heroTag});
  final Movie movie;
  final String? heroTag;
}

const viewWatchlistResult = 'view-watchlist';

class ShowWatchlistNotification extends Notification {}

// Same movie can show in several lists, so the tag includes the list name.
String posterTag(String section, Movie movie) => 'poster-$section-${movie.id}';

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
