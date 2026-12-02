// Enum to filter tasks based on their status
enum TaskFilter {
  all, // Show all tasks
  pending, // Show only tasks that are not completed
  completed, // Show only tasks that are completed
}

// Enum to define task priority levels
enum TaskPriority {
  low(0, 'Low'),
  medium(1, 'Medium'),
  high(2, 'High'),
  urgent(3, 'Urgent');

  const TaskPriority(this.value, this.label);
  final int value;
  final String label;

  static TaskPriority fromValue(int? value) {
    return TaskPriority.values.firstWhere(
      (p) => p.value == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

// Enum to define sorting options for task list
enum SortOption {
  newest, // Sort by newest first
  oldest, // Sort by oldest first
  titleAsc, // Sort by title in ascending order (A-Z)
  titleDesc, // Sort by title in descending order (Z-A)
  priorityHighToLow, // Sort by priority (Urgent -> Low)
  priorityLowToHigh, // Sort by priority (Low -> Urgent)
}
