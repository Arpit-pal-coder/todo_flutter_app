import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../providers/todo_provider.dart';
import '../models/todo.dart';
import '../widgets/todo_list_tile.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabSelection);
    // Add some initial dummy todos
    Future.delayed(Duration.zero, () {
      final todoProvider = Provider.of<TodoProvider>(context, listen: false);
      if (todoProvider.todos.isEmpty) {
        _addDummyData(todoProvider);
      }
    });
  }

  void _addDummyData(TodoProvider provider) {
    final today = DateTime.now();
    provider.addTodo(Todo(
      id: _uuid.v4(),
      title: 'Finish Flutter App',
      description: 'Implement the core logic and UI.',
      dueDate: today.add(const Duration(days: 2)),
      category: TodoCategory.work,
    ));
    provider.addTodo(Todo(
      id: _uuid.v4(),
      title: 'Buy Groceries',
      description: 'Milk, bread, and eggs.',
      dueDate: today,
      category: TodoCategory.shopping,
    ));
    provider.addTodo(Todo(
      id: _uuid.v4(),
      title: 'Read a book',
      dueDate: today.subtract(const Duration(days: 1)),
      category: TodoCategory.personal,
      isCompleted: true,
    ));
    provider.addTodo(Todo(
      id: _uuid.v4(),
      title: 'Go to the Gym',
      dueDate: today.add(const Duration(days: 3)),
      category: TodoCategory.health,
    ));
  }

  void _handleTabSelection() {
    final todoProvider = Provider.of<TodoProvider>(context, listen: false);
    switch (_tabController.index) {
      case 0:
        todoProvider.setFilter(TodoFilter.all);
        break;
      case 1:
        todoProvider.setFilter(TodoFilter.pending);
        break;
      case 2:
        todoProvider.setFilter(TodoFilter.completed);
        break;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddTodoBottomSheet(BuildContext context) {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    DateTime? selectedDate;
    TodoCategory? selectedCategory;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 16,
                  right: 16,
                  top: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Add New To-Do',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description (Optional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: Text(
                        selectedDate == null
                            ? 'Select Due Date'
                            : DateFormat('yyyy-MM-dd').format(selectedDate!),
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2101),
                        );
                        if (pickedDate != null) {
                          setState(() {
                            selectedDate = pickedDate;
                          });
                        }
                      },
                    ),
                    ListTile(
                      title: Text(
                        selectedCategory == null
                            ? 'Select Category'
                            : selectedCategory.toString().split('.').last,
                      ),
                      trailing: const Icon(Icons.arrow_drop_down),
                      onTap: () async {
                        final category = await showDialog<TodoCategory>(
                          context: context,
                          builder: (context) => SimpleDialog(
                            title: const Text('Select Category'),
                            children: TodoCategory.values
                                .map((cat) => SimpleDialogOption(
                                      onPressed: () => Navigator.pop(context, cat),
                                      child: Text(cat.toString().split('.').last),
                                    ))
                                .toList(),
                          ),
                        );
                        if (category != null) {
                          setState(() {
                            selectedCategory = category;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (titleController.text.isNotEmpty &&
                              selectedDate != null &&
                              selectedCategory != null) {
                            final newTodo = Todo(
                              id: _uuid.v4(),
                              title: titleController.text,
                              description: descriptionController.text.isEmpty
                                  ? null
                                  : descriptionController.text,
                              dueDate: selectedDate!,
                              category: selectedCategory!,
                            );
                            Provider.of<TodoProvider>(context, listen: false).addTodo(newTodo);
                            Navigator.pop(context);
                          } else {
                            // Show a snackbar or a dialog for validation
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fill in all required fields.'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Add To-Do'),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StatsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: Consumer<TodoProvider>(
        builder: (context, todoProvider, child) {
          final todos = todoProvider.filteredTodos;
          if (todos.isEmpty) {
            return Center(
              child: Text(
                'No todos found.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }
          return ListView.builder(
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              return TodoListTile(todo: todo);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTodoBottomSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}