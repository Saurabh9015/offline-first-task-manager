import 'package:equatable/equatable.dart';
import '../../domain/entities/task.dart';

abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<Task> allTasks;
  final List<Task> filteredTasks;
  final String selectedFilter;

  const TaskLoaded({
    required this.allTasks,
    required this.filteredTasks,
    required this.selectedFilter,
  });

  @override
  List<Object?> get props => [
    allTasks,
    filteredTasks,
    selectedFilter,
  ];
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object?> get props => [message];
}

/*
import '../../domain/entities/task.dart';

abstract class TaskState {}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

*/
/*class TaskLoaded extends TaskState {
  final List<Task> tasks;

  TaskLoaded(this.tasks);
}*//*

class TaskLoaded extends TaskState {
  final List<Task> allTasks;
  final List<Task> filteredTasks;
  final String selectedFilter;

  TaskLoaded({
    required this.allTasks,
    required this.filteredTasks,
    required this.selectedFilter,
  });
}
class TaskError extends TaskState {
  final String message;

  TaskError(this.message);
}*/
