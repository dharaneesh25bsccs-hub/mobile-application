import 'package:material_ui/material_ui.dart';

class DurationSelector extends StatelessWidget {
  final List<int> durations;
  final int selected;
  final ValueChanged<int> onSelected;

  const DurationSelector({
    super.key,
    required this.durations,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: durations.map((d) {
        final isSelected = d == selected;
        return ChoiceChip(
          label: Text('$d min'),
          selected: isSelected,
          onSelected: (_) => onSelected(d),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        );
      }).toList(),
    );
  }
}
