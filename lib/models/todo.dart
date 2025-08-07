
enum TodoCategory { work, personal, shopping, health, others }

class Todo {
  final String id;
  final String title;
  final String? description;
  final DateTime dueDate;
  final TodoCategory category;
  bool isCompleted;

  Todo({
    required this.id,
    required this.title,
    this.description,
    required this.dueDate,
    required this.category,
    this.isCompleted = false,
  });

  Todo copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TodoCategory? category,
    bool? isCompleted,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}