import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/task_model.dart';
import '../../config/routes.dart';
import '../../config/app_theme.dart';
import '../../widgets/task_card.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/empty_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TaskStatus? _selectedFilter;

  @override
  void initState() {
    super.initState();
    // Fetch tasks on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchTasks();
    });
  }

  Future<void> _onRefresh() async {
    await context.read<TaskProvider>().fetchTasks(refresh: true);
  }

  void _showDeleteConfirmation(BuildContext context, String taskId) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Delete Task'),
            content: const Text(
              'Are you sure you want to delete this task? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final success = await context.read<TaskProvider>().deleteTask(
                    taskId,
                  );
                  if (mounted && success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Task deleted successfully'),
                        backgroundColor: AppTheme.successColor,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TaskFlow'),
            Text(
              'Hello, ${authProvider.user?.name ?? 'User'} 👋',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle theme',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) {
              if (value == 'logout') {
                authProvider.logout();
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          _buildFilterChips(),
          // Task List
          Expanded(
            child: Consumer<TaskProvider>(
              builder: (context, taskProvider, _) {
                switch (taskProvider.state) {
                  case TaskLoadState.initial:
                  case TaskLoadState.loading:
                    return const TaskListShimmer();

                  case TaskLoadState.error:
                    return _buildErrorState(taskProvider);

                  case TaskLoadState.empty:
                    return EmptyState(
                      icon: Icons.task_outlined,
                      title: 'No Tasks Yet',
                      subtitle:
                          'Start by creating your first task to stay organized.',
                      actionLabel: 'Create Task',
                      onAction: () {
                        Navigator.pushNamed(context, AppRoutes.taskCreate);
                      },
                    );

                  case TaskLoadState.loaded:
                    final filteredTasks = taskProvider.getFilteredTasks(
                      _selectedFilter,
                    );
                    if (filteredTasks.isEmpty) {
                      return EmptyState(
                        icon: Icons.filter_list_off_rounded,
                        title: 'No Tasks Found',
                        subtitle:
                            'No tasks match the selected filter. Try a different filter.',
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      color: AppTheme.primaryColor,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 80),
                        itemCount:
                            filteredTasks.length +
                            (taskProvider.isLoadingMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == filteredTasks.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          // Trigger load more when near the end
                          if (index == filteredTasks.length - 2 &&
                              taskProvider.hasMore) {
                            taskProvider.loadMore();
                          }

                          final task = filteredTasks[index];
                          return TaskCard(
                            task: task,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.taskDetail,
                                arguments: task,
                              );
                            },
                            onEdit: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.taskEdit,
                                arguments: task,
                              );
                            },
                            onDelete: () {
                              _showDeleteConfirmation(context, task.id);
                            },
                          );
                        },
                      ),
                    );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.taskCreate);
        },
        icon: const Icon(Icons.add_rounded),
        label: FittedBox(
          child: Text(
            'New Task',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildChip('All', null),
          const SizedBox(width: 8),
          _buildChip('Pending', TaskStatus.pending),
          const SizedBox(width: 8),
          _buildChip('In Progress', TaskStatus.inProgress),
          const SizedBox(width: 8),
          _buildChip('Completed', TaskStatus.completed),
        ],
      ),
    );
  }

  Widget _buildChip(String label, TaskStatus? status) {
    final isSelected = _selectedFilter == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = selected ? status : null;
        });
      },
      selectedColor: AppTheme.primaryColor.withOpacity(0.2),
      checkmarkColor: AppTheme.primaryColor,
      labelStyle: TextStyle(
        color:
            isSelected
                ? AppTheme.primaryColor
                : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildErrorState(TaskProvider taskProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: AppTheme.errorColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Something went wrong',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              taskProvider.errorMessage ?? 'Failed to load tasks',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => taskProvider.fetchTasks(refresh: true),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
