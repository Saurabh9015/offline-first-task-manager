import '../../data/datasources/task_local_datasource.dart';
import '../../data/models/task_model.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';


class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource localDataSource;

  TaskRepositoryImpl(this.localDataSource);

  @override
  Future<void> addTask(Task task) async {
    await localDataSource.addTask(
      TaskModel.fromEntity(task),
    );
  }

  @override
  Future<void> deleteTask(String id) async {
    await localDataSource.deleteTask(id);
  }

  @override
  Future<List<Task>> getTasks() async {
    final tasks = await localDataSource.getTasks();

    return tasks.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> updateTask(Task task) async {
    await localDataSource.updateTask(
      TaskModel.fromEntity(task),
    );
  }
}