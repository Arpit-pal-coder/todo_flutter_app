import 'package:flutter/material.dart';
import '../models/todo.dart';

enum TodoFilter { all, pending, completed }

class TodoProvider with ChangeNotifier {
  final List<Todo> _todos = [];
  TodoFilter _currentFilter = TodoFilter.all;

  List<Todo> get todos => _todos;
  TodoFilter get currentFilter => _currentFilter;

  List<Todo> get filteredTodos {
    switch (_currentFilter) {
      case TodoFilter.pending:
        return _todos.where((todo) => !todo.isCompleted).toList();
      case TodoFilter.completed:
        return _todos.where((todo) => todo.isCompleted).toList();
      case TodoFilter.all:
      default:
        return _todos;
    }
  }

  void addTodo(Todo todo) {
    _todos.add(todo);
    notifyListeners();
  }

  void updateTodoStatus(String id, bool isCompleted) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index].isCompleted = isCompleted;
      notifyListeners();
    }
  }

  void deleteTodo(String id) {
    _todos.removeWhere((todo) => todo.id == id);
    notifyListeners();
  }

  void setFilter(TodoFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  // Grouping methods for the stats screen
  Map<TodoCategory, int> get todosByCategory {
    final map = <TodoCategory, int>{};
    for (var category in TodoCategory.values) {
      map[category] = 0;
    }
    for (var todo in _todos.where((t) => !t.isCompleted)) {
      map.update(todo.category, (value) => value + 1);
    }
    return map;
  }

  Map<int, int> get todosByWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    final map = <int, int>{
      1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0
    };
    for (var todo in _todos.where((t) => !t.isCompleted &&
        t.dueDate.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
        t.dueDate.isBefore(endOfWeek.add(const Duration(days: 1))))
    ) {
      map.update(todo.dueDate.weekday, (value) => value + 1);
    }
    return map;
  }

  Map<int, int> get todosByMonth {
    final now = DateTime.now();
    final map = <int, int>{};
    for (var i = 1; i <= DateTime(now.year, now.month + 1, 0).day; i++) {
      map[i] = 0;
    }
    for (var todo in _todos.where((t) => !t.isCompleted &&
        t.dueDate.year == now.year &&
        t.dueDate.month == now.month)) {
      map.update(todo.dueDate.day, (value) => value + 1);
    }
    return map;
  }
}