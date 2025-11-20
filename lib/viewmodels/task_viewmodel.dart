import '../models/task_model.dart';
import '../services/task_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



class TaskViewModel extends StateNotifier<List<Task>> {
  final TaskService _taskService;

  TaskViewModel(this._taskService) : super([]);


  void loadTasks(String sharedEmail,String userId) {
    _taskService.getTasks(sharedEmail,userId).listen((taskList) {
      state = taskList;
    });
  }

  Future<void> addTask(Task task) async {
    print("TAG @@ Add task");
    await _taskService.addTask(task);
  }

  Future<void> updateTask(Task task) async {
    await _taskService.updateTask(task);
  }

  Future<void> deleteTask(Task task) async {
    if (task.id != null) {
      await _taskService.deleteTask(task.id!);
    }
  }
}



