import 'package:flutter/cupertino.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:note_app_advance/ui/view_task.dart';
import 'package:note_app_advance/ui/widgets/button.dart';
import 'package:note_app_advance/ui/widgets/task_tile.dart';
import '../consts.dart';
import '../controller/task_controller.dart';
import '../models/task.dart';
import 'add_task_bar.dart';
import 'edit_task.dart';
import 'widgets/input_field.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TaskController _taskController = Get.put(TaskController());

  bool isdesc = false;

  @override
  void initState() {
    super.initState();
    _taskController.getTasks();
  }

  @override
  void dispose() {

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Task Manager",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.orange,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              _showFilterMenu();
            },
            icon: const Icon(Icons.filter_list, color: Colors.white),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            // Search Section
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withAlpha(50),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextInputField(
                title: "Search",
                hint: "Search by title...",
                controller: _taskController.searchController,
                max: false,
                onChanged: (value) => _taskController.search(value),
              ),
            ),

            // Stats Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Obx(
                    () => Row(
                  children: [
                    _buildStatCard(
                      title: "Total",
                      count: _taskController.taskList.length,
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      title: "Completed",
                      count: _taskController.taskList
                          .where((t) => t.isCompleted == 1)
                          .length,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      title: "Pending",
                      count: _taskController.taskList
                          .where((t) => t.isCompleted != 1)
                          .length,
                      color: Colors.orange,
                    ),
                  ],
                ),
              ),
            ),

            // Task List
            Expanded(
              child: Obx(
                    () => _taskController.taskList.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: _taskController.taskList.length,
                  itemBuilder: (context, index) {
                    Task task = _taskController.taskList[index];
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 500),
                      child: SlideAnimation(
                        verticalOffset: 50,
                        child: FadeInAnimation(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TaskTile(
                              task: task,
                              onTap: () {
                                Get.to(
                                      () => ViewTask(
                                    title: task.title,
                                    date: task.date,
                                    note: task.desc,
                                  ),
                                )?.then((_) => _taskController.getTasks());
                              },
                              onLongPress: () {
                                _showBottomSheet(context, task);
                              },
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        width: context.screenWidth - 32,
        child: CommonButton(
          title: "Add New Task",
          onPressed: () async {
            await Get.to(() => const AddTask());
            _taskController.getTasks();
          },
          backgroundColor: Colors.orange,
          textColor: Colors.white,
          height: 50,
          borderRadius: 30,
          icon: const Icon(Icons.add, size: 20, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withAlpha(50),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(90)),
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            "No tasks found",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tap the button below to add your first task",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterMenu() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(50),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Filter Tasks",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 20),
            // Filter options using ListTile
            ListTile(
              leading: Icon(Icons.list, color: Colors.orange),
              title: Text(
                "All Tasks",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
              onTap: () {
                _taskController.filterAll();
                Get.back();
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: Colors.grey.shade50,
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text(
                "Completed",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
              onTap: () {
                _taskController.filterCompleted();
                Get.back();
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: Colors.grey.shade50,
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.pending_actions, color: Colors.orange),
              title: Text(
                "Pending",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
              onTap: () {
                _taskController.filterPending();
                Get.back();
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: Colors.grey.shade50,
            ),
            const SizedBox(height: 20),
            // Close button using custom button
            CommonButton(
              title: "Close",
              onPressed: () {
                Get.back();
              },
              backgroundColor: Colors.grey.shade200,
              textColor: Colors.grey.shade700,
              height: 45,
              borderRadius: 12,
            ),
          ],
        ),
      ),
    );
  }

  void _showBottomSheet(BuildContext context, Task task) {
    final isCompleted = task.isCompleted == 1;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(50),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Task title
            Text(
              task.title ?? "Task",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            if ((task.desc ?? "").isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  task.desc ?? "",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            if ((task.date ?? "").isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today, size: 12, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    task.date ?? "",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),

            // Action buttons using custom button
            if (!isCompleted) ...[
              CommonButton(
                title: "Mark as Completed",
                onPressed: () {
                  _taskController.taskCompleted(task.id!);
                  Get.back();
                  VxToast.show(context, msg: "Task completed!");
                },
                backgroundColor: Colors.green,
                textColor: Colors.white,
                height: 45,
                borderRadius: 12,
                icon: const Icon(Icons.check_circle, size: 18, color: Colors.white),
              ),
              const SizedBox(height: 8),
              CommonButton(
                title: "Edit Task",
                onPressed: () {
                  Get.back();
                  Get.to(
                        () => EditTask(
                      id: task.id,
                      title: task.title,
                      desc: task.desc,
                    ),
                  )?.then((_) => _taskController.getTasks());
                },
                backgroundColor: Colors.blue,
                textColor: Colors.white,
                height: 45,
                borderRadius: 12,
                icon: const Icon(Icons.edit, size: 18, color: Colors.white),
              ),
              const SizedBox(height: 8),
            ],

            CommonButton(
              title: "Delete Task",
              onPressed: () {
                _taskController.delete(task);
                Get.back();
                VxToast.show(context, msg: "Task deleted");
              },
              backgroundColor: Colors.red,
              textColor: Colors.white,
              height: 45,
              borderRadius: 12,
              icon: const Icon(Icons.delete, size: 18, color: Colors.white),
            ),

            const SizedBox(height: 8),

            CommonButton(
              title: "Close",
              onPressed: () {
                Get.back();
              },
              backgroundColor: Colors.grey.shade200,
              textColor: Colors.grey.shade700,
              height: 45,
              borderRadius: 12,
              icon: const Icon(Icons.close, size: 18),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
