import 'package:flutter/material.dart';

class TaskFilterBar extends StatelessWidget {
  final String selectedFilter;
  final Function(String) onSelected;

  const TaskFilterBar({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      'All',
      'Completed',
      'Pending',
    ];

    return Wrap(
      spacing: 8,
      children: filters.map((filter) {
        return ChoiceChip(
          label: Text(filter),
          selected: selectedFilter == filter,
          onSelected: (_) => onSelected(filter),
        );
      }).toList(),
    );
  }
}