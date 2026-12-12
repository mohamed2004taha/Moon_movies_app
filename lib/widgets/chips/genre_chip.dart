import 'package:material_ui/material_ui.dart';

class GenreChip extends StatelessWidget {
  const GenreChip({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label));
  }
}
