import 'package:material_ui/material_ui.dart';

class MoodChip extends StatelessWidget {
  final String mood;
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  const MoodChip({
    super.key,
    required this.mood,
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text('$emoji $mood'),
      selected: selected,
      onSelected: (_) => onTap(),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    );
  }
}
