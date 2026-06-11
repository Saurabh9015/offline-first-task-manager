import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';

import '../widgets/empty_state_widget.dart';
import '../widgets/task_filter_bar.dart';
import '../widgets/task_tile.dart';

import 'add_edit_task_page.dart';

// ─── Design Tokens (Matches AddEditTaskPage) ──────────────────────────────────
class _C {
  static const scaffoldBg = Color(0xFFF0F2F8);
  static const white      = Color(0xFFFFFFFF);
  static const gradStart  = Color(0xFF2563EB);
  static const gradEnd    = Color(0xFF7C3AED);
  static const primary    = Color(0xFF2563EB);
  static const ink        = Color(0xFF0F172A);
  static const inkMid     = Color(0xFF475569);
  static const inkLight   = Color(0xFF94A3B8);
  static const stroke     = Color(0xFFE2E8F0);
  static const high       = Color(0xFFDC2626);
  static const shadow1    = Color(0x14000000);
  static const shadow2    = Color(0x08000000);
}

class _S {
  static const h1 = TextStyle(
    fontSize: 26, fontWeight: FontWeight.w800,
    color: Colors.white, letterSpacing: -0.5,
  );
  static const h1Sub = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: Color(0xB3FFFFFF),
  );
  static const sectionLabel = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w700,
    color: _C.inkLight, letterSpacing: 1.2,
  );
}

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TaskCubit>().loadTasks();
      }
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void navigateToAddTask() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditTaskPage()),
    );
  }

  void navigateToEditTask(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditTaskPage(task: task)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _C.scaffoldBg,
        floatingActionButton: _buildFab(),
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: BlocBuilder<TaskCubit, TaskState>(
                builder: (context, state) {
                  if (state is TaskLoading) {
                    return const Center(child: CircularProgressIndicator(color: _C.primary));
                  }

                  if (state is TaskError) {
                    return Center(child: Text(state.message));
                  }

                  if (state is TaskLoaded) {
                    return Column(
                      children: [
                        _buildFilterSection(state),
                        Expanded(
                          child: state.filteredTasks.isEmpty
                              ? const EmptyStateWidget()
                              : _buildTaskList(state.filteredTasks),
                        ),
                      ],
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header (Matching Reference) ───────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_C.gradStart, _C.gradEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Task Manager', style: _S.h1),
                      SizedBox(height: 4),
                      Text('Stay organized and productive', style: _S.h1Sub),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 24),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Filter Bar ───────────────────────────────────────────────────────────────
  Widget _buildFilterSection(TaskLoaded state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('FILTER TASKS', style: _S.sectionLabel),
          const SizedBox(height: 12),
          TaskFilterBar(
            selectedFilter: state.selectedFilter,
            onSelected: (filter) {
              context.read<TaskCubit>().filterTasks(filter);
            },
          ),
        ],
      ),
    );
  }

  // ── Animated Task List ───────────────────────────────────────────────────────
  Widget _buildTaskList(List<Task> tasks) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return AnimatedBuilder(
          animation: _animCtrl,
          builder: (context, child) {
            final delay = (index * 0.05).clamp(0.0, 1.0);
            final curve = Curves.easeOutCubic.transform(
              (_animCtrl.value - delay).clamp(0.0, 1.0),
            );
            return Opacity(
              opacity: curve,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - curve)),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildDismissibleTask(task),
          ),
        );
      },
    );
  }

  // ── Professional Card Style Task ─────────────────────────────────────────────
  Widget _buildDismissibleTask(Task task) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 25),
        decoration: BoxDecoration(
          color: _C.high,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
      ),
      onDismissed: (_) async {
        await context.read<TaskCubit>().deleteTask(task.id);
        if (!mounted) return;

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              content: const Text('Task deleted'),
              action: SnackBarAction(
                label: 'UNDO',
                textColor: Colors.amberAccent,
                onPressed: () => context.read<TaskCubit>().addTask(task),
              ),
            ),
          );
      },
      child: Container(
        decoration: BoxDecoration(
          color: _C.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _C.stroke),
          boxShadow: const [
            BoxShadow(color: _C.shadow1, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: TaskTile(
          task: task,
          onEdit: () => navigateToEditTask(task),
          onDelete: () => context.read<TaskCubit>().deleteTask(task.id),
          onCompleted: (_) => context.read<TaskCubit>().toggleTask(task),
        ),
      ),
    );
  }

  // ── Gradient FAB ─────────────────────────────────────────────────────────────
  Widget _buildFab() {
    return Container(
      height: 60, width: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_C.gradStart, _C.gradEnd],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _C.primary.withOpacity(0.4),
            blurRadius: 15, offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: navigateToAddTask,
          customBorder: const CircleBorder(),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
        ),
      ),
    );
  }
}

/*
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';

import '../widgets/empty_state_widget.dart';
import '../widgets/task_filter_bar.dart';
import '../widgets/task_tile.dart';

import 'add_edit_task_page.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  @override
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TaskCubit>().loadTasks();
      }
    });
  }

  void navigateToAddTask() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddEditTaskPage(),
      ),
    );
  }

  void navigateToEditTask(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditTaskPage(
          task: task,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Task Manager',
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: navigateToAddTask,
        child: const Icon(Icons.add),
      ),

      body: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is TaskError) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is TaskLoaded) {
            if (state.filteredTasks.isEmpty) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TaskFilterBar(
                      selectedFilter:
                      state.selectedFilter,
                      onSelected: (filter) {
                        context
                            .read<TaskCubit>()
                            .filterTasks(filter);
                      },
                    ),
                  ),
                  const Expanded(
                    child: EmptyStateWidget(),
                  ),
                ],
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TaskFilterBar(
                    selectedFilter:
                    state.selectedFilter,
                    onSelected: (filter) {
                      context
                          .read<TaskCubit>()
                          .filterTasks(filter);
                    },
                  ),
                ),

                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                  child: ListView.builder(
                    itemCount:
                    state.filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task =
                      state.filteredTasks[index];

                      return Dismissible(
                        key: Key(task.id),

                        background: Container(
                          color: Colors.red,
                          alignment:
                          Alignment.centerRight,
                          padding:
                          const EdgeInsets.only(
                            right: 20,
                          ),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),

                        onDismissed: (_) async {
                          await context.read<TaskCubit>().deleteTask(task.id);

                          if (!context.mounted) return;

                          final messenger = ScaffoldMessenger.of(context);

                          messenger
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                duration: const Duration(seconds: 3),
                                behavior: SnackBarBehavior.floating,
                                margin: const EdgeInsets.all(16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                content: const Row(
                                  children: [
                                    Icon(
                                      Icons.delete_outline,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 12),
                                    Text('Task deleted'),
                                  ],
                                ),
                                action: SnackBarAction(
                                  label: 'UNDO',
                                  onPressed: () {
                                    context.read<TaskCubit>().addTask(task);
                                  },
                                ),
                              ),
                            );
                        },

                        child: TaskTile(
                          task: task,

                          onEdit: () {
                            navigateToEditTask(task);
                          },

                          onDelete: () {
                            context
                                .read<TaskCubit>()
                                .deleteTask(
                              task.id,
                            );
                          },

                          onCompleted: (_) {
                            context
                                .read<TaskCubit>()
                                .toggleTask(task);
                          },
                        ),
                      );
                    },
                  ),
          ),
                ),
              ],
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}*/
