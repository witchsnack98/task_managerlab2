// Main entry point for Task Manager application
import '../lib/task_manager.dart';
import '../lib/task.dart';
import '../lib/storage.dart';
import 'dart:io';

// Make main async to use await
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runApp();
}

Future<void> runApp() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');
  
  // Load existing tasks
  print('\n--- Loading Tasks ---');
  final loadedTasks = await storage.loadTasks();
  for (var task in loadedTasks) {
    manager.addTask(task);
  }
  
  if (manager.allTasks.isNotEmpty) {
    print('Loaded ${manager.allTasks.length} task(s).');
  } else {
    print('No tasks found. Adding sample tasks...');
    manager.addTask(Task(
      id: '1',
      title: 'Learn Async Programming',
      description: 'Master async/await in Dart',
      dueDate: DateTime.now().add(Duration(days: 3)),
    ));
    manager.addTask(Task(
      id: '2',
      title: 'Master Future and await',
      description: 'Understand Future, async, and await keywords',
    ));
  }
  
  // Interactive menu loop
  bool isRunning = true;
  while (isRunning) {
    _displayMenu();
    final choice = stdin.readLineSync() ?? '';
    
    switch (choice) {
      case '1':
        await _addTask(manager);
        break;
      case '2':
        _displayAllTasks(manager);
        break;
      case '3':
        await _searchTaskByTitle(manager);
        break;
      case '4':
        await _updateTask(manager);
        break;
      case '5':
        await _deleteTask(manager);
        break;
      case '6':
        _displayTaskStats(manager);
        break;
      case '7':
        _completeTask(manager);
        break;
      case '8':
        print('\n--- Saving Tasks ---');
        await storage.saveTasks(manager.allTasks);
        print('Tasks saved successfully!');
        break;
      case '9':
        print('\n--- Saving and Exiting ---');
        await storage.saveTasks(manager.allTasks);
        print('Thank you for using Task Manager!');
        isRunning = false;
        break;
      default:
        print('Invalid choice. Please try again.');
    }
    
    if (isRunning && choice != '2' && choice != '6') {
      print('\nPress Enter to continue...');
      stdin.readLineSync();
    }
  }
}

void _displayMenu() {
  print('\n========== TASK MANAGER MENU ==========');
  print('1. Add new task');
  print('2. Display all tasks');
  print('3. Search task by title');
  print('4. Update task');
  print('5. Delete task');
  print('6. Display task statistics');
  print('7. Mark task as completed');
  print('8. Save tasks to file');
  print('9. Save and Exit');
  print('======================================');
  stdout.write('Enter your choice (1-9): ');
}

Future<void> _addTask(TaskManager manager) async {
  print('\n--- Add New Task ---');
  
  stdout.write('Enter task ID: ');
  final id = stdin.readLineSync() ?? '';
  
  if (id.isEmpty) {
    print('Error: Task ID cannot be empty!');
    return;
  }
  
  stdout.write('Enter task title: ');
  final title = stdin.readLineSync() ?? '';
  
  if (title.isEmpty) {
    print('Error: Task title cannot be empty!');
    return;
  }
  
  stdout.write('Enter task description (optional): ');
  final description = stdin.readLineSync() ?? '';
  
  stdout.write('Enter due date (YYYY-MM-DD) or press Enter for none: ');
  final dueDateStr = stdin.readLineSync() ?? '';
  
  DateTime? dueDate;
  if (dueDateStr.isNotEmpty) {
    try {
      dueDate = DateTime.parse(dueDateStr);
    } catch (e) {
      print('Error: Invalid date format. Using no due date.');
    }
  }
  
  final task = Task(
    id: id,
    title: title,
    description: description,
    dueDate: dueDate,
  );
  
  if (manager.addTask(task)) {
    print('✓ Task added successfully!');
  } else {
    print('✗ Error: Task ID already exists!');
  }
}

void _displayAllTasks(TaskManager manager) {
  print('\n--- All Tasks ---');
  if (manager.allTasks.isEmpty) {
    print('No tasks found.');
    return;
  }
  
  for (int i = 0; i < manager.allTasks.length; i++) {
    print('${i + 1}. ${manager.allTasks[i]}');
  }
}

Future<void> _searchTaskByTitle(TaskManager manager) async {
  print('\n--- Search Task by Title ---');
  
  stdout.write('Enter keyword to search: ');
  final keyword = stdin.readLineSync() ?? '';
  
  if (keyword.isEmpty) {
    print('Error: Keyword cannot be empty!');
    return;
  }
  
  final results = manager.searchByTitle(keyword);
  
  if (results.isEmpty) {
    print('No tasks found matching "$keyword"');
  } else {
    print('Found ${results.length} task(s):');
    for (int i = 0; i < results.length; i++) {
      print('${i + 1}. ${results[i]}');
    }
  }
}

Future<void> _updateTask(TaskManager manager) async {
  print('\n--- Update Task ---');
  
  _displayAllTasks(manager);
  
  if (manager.allTasks.isEmpty) {
    return;
  }
  
  stdout.write('Enter task ID to update: ');
  final id = stdin.readLineSync() ?? '';
  
  final task = manager.findTaskById(id);
  if (task == null) {
    print('✗ Task not found!');
    return;
  }
  
  print('Current task: $task');
  
  stdout.write('Enter new title (leave empty to keep current): ');
  final newTitle = stdin.readLineSync();
  
  stdout.write('Enter new description (leave empty to keep current): ');
  final newDescription = stdin.readLineSync();
  
  stdout.write('Enter new due date (YYYY-MM-DD) (leave empty to keep current): ');
  final dueDateStr = stdin.readLineSync();
  
  DateTime? newDueDate;
  if (dueDateStr != null && dueDateStr.isNotEmpty) {
    try {
      newDueDate = DateTime.parse(dueDateStr);
    } catch (e) {
      print('Error: Invalid date format.');
    }
  }
  
  final success = manager.updateTask(
    id,
    title: newTitle != null && newTitle.isNotEmpty ? newTitle : null,
    description: newDescription != null && newDescription.isNotEmpty ? newDescription : null,
    dueDate: newDueDate,
  );
  
  if (success) {
    print('✓ Task updated successfully!');
    print('Updated task: ${manager.findTaskById(id)}');
  } else {
    print('✗ Error updating task!');
  }
}

Future<void> _deleteTask(TaskManager manager) async {
  print('\n--- Delete Task ---');
  
  _displayAllTasks(manager);
  
  if (manager.allTasks.isEmpty) {
    return;
  }
  
  stdout.write('Enter task ID to delete: ');
  final id = stdin.readLineSync() ?? '';
  
  if (id.isEmpty) {
    print('Error: Task ID cannot be empty!');
    return;
  }
  
  final task = manager.findTaskById(id);
  if (task == null) {
    print('✗ Task not found!');
    return;
  }
  
  print('Task to delete: $task');
  stdout.write('Are you sure? (yes/no): ');
  final confirm = stdin.readLineSync()?.toLowerCase() ?? '';
  
  if (confirm == 'yes' || confirm == 'y') {
    if (manager.removeTask(id)) {
      print('✓ Task deleted successfully!');
    } else {
      print('✗ Error deleting task!');
    }
  } else {
    print('Delete cancelled.');
  }
}

void _displayTaskStats(TaskManager manager) {
  print('\n--- Task Statistics ---');
  final stats = manager.getTaskStats();
  print('Total tasks: ${stats['total']}');
  print('Pending tasks: ${stats['pending']}');
  print('Completed tasks: ${stats['completed']}');
  print('Overdue tasks: ${stats['overdue']}');
}

void _completeTask(TaskManager manager) {
  print('\n--- Mark Task as Completed ---');
  
  _displayAllTasks(manager);
  
  if (manager.allTasks.isEmpty) {
    return;
  }
  
  stdout.write('Enter task ID to complete: ');
  final id = stdin.readLineSync() ?? '';
  
  final task = manager.findTaskById(id);
  if (task == null) {
    print('✗ Task not found!');
    return;
  }
  
  if (task.isCompleted) {
    print('This task is already completed.');
    return;
  }
  
  task.complete();
  print('✓ Task marked as completed!');
  print('Updated task: $task');
}