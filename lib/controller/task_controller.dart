import 'package:get/get.dart';
import '../consts.dart';
import '../db/db_helper.dart';
import '../models/task.dart';

class TaskController extends GetxController {
  final searchController = TextEditingController();
  var taskList = <Task>[].obs;
  var filteredTasks = <Task>[].obs;
  String searchQuery = '';

  void search(String query) {
    searchQuery = query;
    if (query.isEmpty) {
      filteredTasks.value = taskList;
    } else {
      filteredTasks.value = taskList
          .where((task) => task.title!
          .toLowerCase()
          .contains(query.toLowerCase()))
          .toList();
    }
  }

  void filterAll() {
    // Reset to show all tasks
    filteredTasks.value = taskList;
  }

  void filterCompleted() {
    filteredTasks.value = taskList
        .where((task) => task.isCompleted == 1)
        .toList();
  }

  void filterPending() {
    filteredTasks.value = taskList
        .where((task) => task.isCompleted != 1)
        .toList();
  }



  Future<int> addTask({Task? task}) async {
    return await DBHelper.insert(task);
  }

  void getTasks() async {
    List<Map<String, dynamic>> tasks = await DBHelper.query();
    taskList.assignAll(tasks.map((data) => new Task.fromJson(data)).toList());
  }

  void delete(Task task) {
    DBHelper.delete(task);
    getTasks();
  }

  Future<void> taskEdit(int id,String title,String desc) async {
    await DBHelper.updateData(id,title,desc);
    getTasks();
  }

  void taskCompleted(int id) async {
    await DBHelper.update(id);
    getTasks();
  }
}
