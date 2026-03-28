import 'package:flutter/cupertino.dart';
import 'package:note_app_advance/ui/widgets/input_field.dart';
import '../consts.dart';
import '../controller/task_controller.dart';
import '../models/task.dart';
import 'widgets/button.dart';

class EditTask extends StatefulWidget {
  final dynamic id;
  final dynamic title;
  final dynamic desc;

  const EditTask({super.key, this.id, this.desc, this.title});

  @override
  State<EditTask> createState() => _EditTaskState();
}

class _EditTaskState extends State<EditTask> {
  final TaskController _taskController = Get.put(TaskController());
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isDataChanged = false;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.title ?? "";
    _descController.text = widget.desc ?? "";

    // Add listeners to detect changes
    _titleController.addListener(_onDataChanged);
    _descController.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_onDataChanged);
    _descController.removeListener(_onDataChanged);
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _onDataChanged() {
    if (_titleController.text != widget.title ||
        _descController.text != widget.desc) {
      setState(() {
        _isDataChanged = true;
      });
    } else {
      setState(() {
        _isDataChanged = false;
      });
    }
  }

  void _validateAndUpdate() {
    if (_formKey.currentState?.validate() ?? false) {
      if (!_isDataChanged) {
        VxToast.show(
          context,
          msg: "No changes to update",
          bgColor: Colors.orange,
          textColor: Colors.white,
        );
        return;
      }
      _updateTask();
    }
  }

  Future<void> _updateTask() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _taskController.taskEdit(
        widget.id,
        _titleController.text,
        _descController.text,
      );

      VxToast.show(
        context,
        msg: "Task updated successfully!",
        bgColor: Colors.green,
        textColor: Colors.white,
        position: VxToastPosition.bottom,
      );
      Get.back();
    } catch (e) {
      VxToast.show(
        context,
        msg: "Failed to update task",
        bgColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Edit Task",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.orange,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            if (_isDataChanged) {
              _showDiscardDialog();
            } else {
              Get.back();
            }
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with icon
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit_note,
                    size: 50,
                    color: Colors.orange.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Form Title
              Text(
                "Edit Task Details",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Update your task information below",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),

              // Title Input Field
              TextInputField(
                title: "Task Title *",
                hint: "Enter task title",
                controller: _titleController,
                max: false,
                onChanged: (value) => setState(() {}),
              ),

              const SizedBox(height: 20),

              // Description Input Field
              TextInputField(
                title: "Description *",
                hint: "Enter task description",
                controller: _descController,
                max: true,
                onChanged: (value) => setState(() {}),
              ),

              // Character count for description
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "${_descController.text.length}/500",
                  style: TextStyle(
                    fontSize: 11,
                    color: _descController.text.length > 500
                        ? Colors.red
                        : Colors.grey.shade500,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Preview Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.orange.shade50,
                      Colors.orange.shade100.withOpacity(0.3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.preview,
                          size: 16,
                          color: Colors.orange.shade700,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Preview",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _titleController.text.isEmpty
                          ? "Task title will appear here"
                          : _titleController.text,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    if (_descController.text.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        _descController.text,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (_descController.text.isEmpty)
                      Text(
                        "Description will appear here",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Action Buttons
              Column(
                children: [
                  // Update Button using custom button
                  CommonButton(
                    title: _isLoading ? "Updating..." : "Update Task",
                    onPressed: _isLoading ? null : _validateAndUpdate,
                    backgroundColor: Colors.orange,
                    textColor: Colors.white,
                    width: double.infinity,
                    height: 50,
                    borderRadius: 12,
                    isLoading: _isLoading,
                    icon: _isLoading
                        ? null
                        : const Icon(Icons.update, size: 20, color: Colors.white),
                  ),

                  const SizedBox(height: 12),

                  // Cancel Button using custom button
                  CommonButton(
                    title: "Cancel",
                    onPressed: () {
                      if (_isDataChanged) {
                        _showDiscardDialog();
                      } else {
                        Get.back();
                      }
                    },
                    backgroundColor: Colors.grey.shade200,
                    textColor: Colors.grey.shade700,
                    width: double.infinity,
                    height: 50,
                    borderRadius: 12,
                    icon: const Icon(Icons.cancel, size: 20),
                  ),
                ],
              ),

            ],
          ),
        ),
      ),
    );
  }

  void _showDiscardDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text("Discard Changes?"),
        content: const Text("You have unsaved changes. Are you sure you want to discard them?"),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              "Cancel",
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text("Discard"),
          ),
        ],
      ),
    );
  }


}
