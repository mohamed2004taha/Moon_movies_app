import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import 'cards/movie_poster_card.dart';

class MovieGrid extends StatelessWidget {
  const MovieGrid(this.movies, this.open, {this.showGenre = false, super.key});
  final List<Movie> movies;
  final ValueChanged<Movie> open;
  final bool showGenre;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth >= 570 ? 3 : 2;
      final width = (box.maxWidth - 12 * (columns - 1)) / columns;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final m in movies)
            SizedBox(
              width: width,
              child: MoviePosterCard(
                title: m.title,
                rating: m.rating,
                releaseYear: m.year,
                genre: showGenre ? m.genres.firstOrNull : null,
                posterImage: movieImage(m.poster),
                onTap: () => open(m),
              ),
            ),
        ],
      );
    },
  );
}

ImageProvider movieImage(String path) =>
    path.startsWith('https://') ? NetworkImage(path) : AssetImage(path);

Widget artwork(String path) => Image(
  image: movieImage(path),
  fit: BoxFit.cover,
  errorBuilder: (_, _, _) => const Center(child: Icon(Icons.movie_outlined)),
);
