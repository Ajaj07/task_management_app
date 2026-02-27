import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/task/task_form_screen.dart';
import '../screens/task/task_detail_screen.dart';
import '../models/task_model.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String taskCreate = '/task/create';
  static const String taskEdit = '/task/edit';
  static const String taskDetail = '/task/detail';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), settings);
      case login:
        return _buildRoute(const LoginScreen(), settings);
      case register:
        return _buildRoute(const RegisterScreen(), settings);
      case home:
        return _buildRoute(const HomeScreen(), settings);
      case taskCreate:
        return _buildRoute(const TaskFormScreen(), settings);
      case taskEdit:
        final task = settings.arguments as TaskModel;
        return _buildRoute(TaskFormScreen(task: task), settings);
      case taskDetail:
        final task = settings.arguments as TaskModel;
        return _buildRoute(TaskDetailScreen(task: task), settings);
      default:
        return _buildRoute(const SplashScreen(), settings);
    }
  }

  static MaterialPageRoute _buildRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
