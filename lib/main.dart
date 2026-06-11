import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'features/task/data/datasources/task_local_datasource.dart';
import 'features/task/data/datasources/task_local_datasource_impl.dart';
import 'features/task/data/models/task_model.dart';
import 'features/task/data/repositories/task_repository_impl.dart';

import 'features/task/domain/usecases/add_task_usecase.dart';
import 'features/task/domain/usecases/delete_task_usecase.dart';
import 'features/task/domain/usecases/get_tasks_usecase.dart';
import 'features/task/domain/usecases/toggle_task_usecase.dart';
import 'features/task/domain/usecases/update_task_usecase.dart';

import 'features/task/presentation/cubit/task_cubit.dart';
import 'features/task/presentation/pages/task_list_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(TaskModelAdapter());

  final taskBox =
  await Hive.openBox<TaskModel>('tasks_box');

  final TaskLocalDataSource localDataSource =
  TaskLocalDataSourceImpl(taskBox);

  final repository =
  TaskRepositoryImpl(localDataSource);

  runApp(
    MyApp(
      repository: repository,
    ),
  );
}

class MyApp extends StatelessWidget {
  final TaskRepositoryImpl repository;

  const MyApp({
    super.key,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TaskCubit(
        getTasksUseCase:
        GetTasksUseCase(repository),
        addTaskUseCase:
        AddTaskUseCase(repository),
        updateTaskUseCase:
        UpdateTaskUseCase(repository),
        deleteTaskUseCase:
        DeleteTaskUseCase(repository),
        toggleTaskUseCase:
        ToggleTaskUseCase(repository),
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Task Manager',
        theme: AppTheme.lightTheme,
        home: const TaskListPage(),
      ),
    );
  }
}