import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../models/movie.dart';
import 'cards/movie_poster_card.dart';

class MovieGrid extends StatelessWidget {
  const MovieGrid(
    this.movies, {
    required this.section,
    this.showGenre = false,
    super.key,
  });

  final List<Movie> movies;

  final String section;
  final bool showGenre;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: movieGridDelegate(context, box.maxWidth),
      itemCount: movies.length,
      itemBuilder: (context, index) =>
          MovieCard(movies[index], section: section, showGenre: showGenre),
    ),
  );
}

// 2:3 poster + two lines of text.
SliverGridDelegate movieGridDelegate(BuildContext context, double width) {
  const spacing = 12.0;
  final columns = width >= 570 ? 3 : 2;
  final cellWidth = (width - spacing * (columns - 1)) / columns;
  final textHeight = MediaQuery.textScalerOf(context).scale(44);
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    crossAxisSpacing: spacing,
    mainAxisSpacing: spacing,
    mainAxisExtent: cellWidth * 1.5 + textHeight + 32,
  );
}

class MovieCard extends StatelessWidget {
  const MovieCard(
    this.movie, {
    required this.section,
    this.showGenre = false,
    super.key,
  });

  final Movie movie;
  final String section;
  final bool showGenre;

  @override
  Widget build(BuildContext context) {
    final tag = posterTag(section, movie);
    return MoviePosterCard(
      title: movie.title,
      rating: movie.rating,
      releaseYear: movie.year,
      genre: showGenre ? movie.genres.firstOrNull : null,
      posterImage: movieImage(movie.poster),
      heroTag: tag,
      onTap: () => openMovie(context, movie, heroTag: tag),
    );
  }
}

ImageProvider movieImage(String path) =>
    path.startsWith('https://') ? NetworkImage(path) : AssetImage(path);

Widget artwork(String path) => Image(
  image: movieImage(path),
  fit: BoxFit.cover,
  errorBuilder: (_, _, _) => const Center(child: Icon(Icons.movie_outlined)),
);
