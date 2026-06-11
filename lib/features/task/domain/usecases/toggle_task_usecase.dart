import '../entities/task.dart';
import '../repositories/task_repository.dart';

class ToggleTaskUseCase {
  final TaskRepository repository;

  ToggleTaskUseCase(this.repository);

  Future<void> call(Task task) async {
    await repository.updateTask(
      task.copyWith(
        isCompleted: !task.isCompleted,
      ),
    );
  }
}

/*
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class ToggleTaskUseCase {
  final TaskRepository repository;

  ToggleTaskUseCase(this.repository);

  Future<void> call(Task task) async {
    final updatedTask = Task(
      id: task.id,
      title: task.title,
      description: task.description,
      dueDate: task.dueDate,
      priority: task.priority,
      isCompleted: !task.isCompleted,
    );

    await repository.updateTask(updatedTask);
  }
}*/
