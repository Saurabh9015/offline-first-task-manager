import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../../domain/usecases/add_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/toggle_task_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';

import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final GetTasksUseCase getTasksUseCase;
  final AddTaskUseCase addTaskUseCase;
  final UpdateTaskUseCase updateTaskUseCase;
  final DeleteTaskUseCase deleteTaskUseCase;
  final ToggleTaskUseCase toggleTaskUseCase;

  TaskCubit({
    required this.getTasksUseCase,
    required this.addTaskUseCase,
    required this.updateTaskUseCase,
    required this.deleteTaskUseCase,
    required this.toggleTaskUseCase,
  }) : super(TaskInitial());

  Future<void> loadTasks() async {
    try {
      emit(TaskLoading());

      final tasks = await getTasksUseCase();

      emit(
        TaskLoaded(
          allTasks: tasks,
          filteredTasks: tasks,
          selectedFilter: 'All',
        ),
      );    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> addTask(Task task) async {
    try {
      await addTaskUseCase(task);

      await loadTasks();
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await updateTaskUseCase(task);

      await loadTasks();
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await deleteTaskUseCase(id);

      await loadTasks();
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> toggleTask(Task task) async {
    try {
      await toggleTaskUseCase(task);

      await loadTasks();
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }
  void filterTasks(String filter) {
    if (state is! TaskLoaded) return;

    final currentState = state as TaskLoaded;

    List<Task> filtered;

    switch (filter) {
      case 'Completed':
        filtered = currentState.allTasks
            .where((task) => task.isCompleted)
            .toList();
        break;

      case 'Pending':
        filtered = currentState.allTasks
            .where((task) => !task.isCompleted)
            .toList();
        break;

      default:
        filtered = currentState.allTasks;
    }

    emit(
      TaskLoaded(
        allTasks: currentState.allTasks,
        filteredTasks: filtered,
        selectedFilter: filter,
      ),
    );
  }
}
