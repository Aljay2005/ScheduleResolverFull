import 'package:flutter/material.dart';
import '../models/task_model.dart';
import 'package:uuid/uuid.dart';

class ScheduleProvider extends ChangeNotifier {
  final List<TaskModel> _tasks = [];
  final Uuid _uuid = const Uuid();

  // Getter returns a sorted list so the UI always looks organized
  List<TaskModel> get tasks {
    final sortedList = List<TaskModel>.from(_tasks);
    sortedList.sort((a, b) {
      // First sort by date
      int dateCompare = a.date.compareTo(b.date);
      if (dateCompare != 0) return dateCompare;

      // Then sort by start time (hour then minute)
      if (a.startTime.hour != b.startTime.hour) {
        return a.startTime.hour.compareTo(b.startTime.hour);
      }
      return a.startTime.minute.compareTo(b.startTime.minute);
    });
    return sortedList;
  }

  void addTask({
    required String title,
    required String category,
    required DateTime date,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required int urgency,
    required int importance,
    required double estimatedEffortHours,
    required String energyLevel,
  }) {
    // Basic Validation: Ensure end time is after start time
    final startMinutes = startTime.hour * 60 + startTime.minute;
    final endMinutes = endTime.hour * 60 + endTime.minute;

    if (endMinutes <= startMinutes) {
      // In a real app, you might want to throw an error or return a bool
      debugPrint("Warning: End time is before start time for task: $title");
    }

    final newTask = TaskModel(
      id: _uuid.v4(),
      title: title,
      category: category,
      date: date,
      startTime: startTime,
      endTime: endTime,
      urgency: urgency,
      importance: importance,
      estimatedEffortHours: estimatedEffortHours,
      energyLevel: energyLevel,
    );

    _tasks.add(newTask);
    notifyListeners();
  }

  void removeTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  // Helpful addition: Clear all tasks (useful after AI resolves conflicts)
  void clearAllTasks() {
    _tasks.clear();
    notifyListeners();
  }
}