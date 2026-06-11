import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';

class PriorityChip extends StatelessWidget {
  final TaskPriority priority;

  const PriorityChip({
    super.key,
    required this.priority,
  });

  @override
  Widget build(BuildContext context) {
//    Color color;
    Color color = Colors.green;

    switch (priority) {
      case TaskPriority.high:
        color = Colors.red;
        break;

      case TaskPriority.medium:
        color = Colors.orange;
        break;

      case TaskPriority.low:
        color = Colors.green;
        break;
    }

    return Chip(
      label: Text(priority.name.toUpperCase()),
      backgroundColor: color.withValues(alpha: 0.15),    );
  }
}