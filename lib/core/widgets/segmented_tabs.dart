import 'package:flutter/material.dart';

/// Scrollable, accessible tab chips for compact and expanded layouts.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (var index = 0; index < labels.length; index++) ...[
          if (index != 0) const SizedBox(width: 8),
          ChoiceChip(
            label: Text(labels[index]),
            selected: selectedIndex == index,
            showCheckmark: false,
            onSelected: (_) => onChanged(index),
          ),
        ],
      ],
    ),
  );
}
