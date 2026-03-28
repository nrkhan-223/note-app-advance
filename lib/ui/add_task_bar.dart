import 'package:flutter/cupertino.dart';
import 'package:note_app_advance/ui/widgets/input_field.dart';
import '../consts.dart';
import '../controller/task_controller.dart';
import '../models/task.dart';
import 'widgets/button.dart';

class AddTask extends StatefulWidget {
  const AddTask({super.key});

  @override
  State<AddTask> createState() => _AddTaskState();
}

class _AddTaskState extends State<AddTask> {
  final TaskController _taskController = Get.put(TaskController());
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.orange,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.orange,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }



  void _validationData() {
    if (_formKey.currentState?.validate() ?? false) {
      _addTaskToDb();
    }
  }

  Future<void> _addTaskToDb() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String dateTime = _selectedDate != null
          ? _selectedDate!.toLocal().toString().split(' ')[0]
          : DateTime.now().toString().split(' ')[0];

      if (_selectedTime != null) {
        dateTime += " at ${_selectedTime!.format(context)}";
      }

      await _taskController.addTask(
        task: Task(
          desc: _descController.text,
          title: _titleController.text,
          date: dateTime,
          isCompleted: 0,
        ),
      );

      VxToast.show(
        context,
        msg: "Task created successfully!",
        bgColor: Colors.green,
        textColor: Colors.white,
        position:VxToastPosition.bottom,
      );
      Get.back();
    } catch (e) {
      VxToast.show(
        context,
        msg: "Failed to create task",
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
          "Add New Task",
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
          onPressed: () => Get.back(),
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
              // Header
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.orange.shade100,
                        Colors.orange.shade50,
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.assignment_add,
                    size: 50,
                    color: Colors.orange.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Form Title
              Text(
                "Create New Task",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Fill in the details below to create a new task",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),

              // Title Input
              TextInputField(
                title: "Task Title *",
                hint: "Enter a descriptive title",
                controller: _titleController,
                max: false,
                onChanged: (value) => setState(() {}),
              ),
              if (_titleController.text.isNotEmpty && _titleController.text.length < 3)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 8),
                  child: Text(
                    "Minimum 3 characters required",
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // Description Input
              TextInputField(
                title: "Description *",
                hint: "Enter detailed description",
                controller: _descController,
                max: true,
                onChanged: (value) => setState(() {}),
              ),

              // Character count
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

              const SizedBox(height: 20),

              // Date Picker
              Container(
                margin: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Due Date (Optional)",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    GestureDetector(
                      onTap: _selectDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 20,
                              color: Colors.orange.shade700,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _selectedDate != null
                                  ? "${_selectedDate!.toLocal()}".split(' ')[0]
                                  : "Select due date",
                              style: TextStyle(
                                fontSize: 14,
                                color: _selectedDate != null
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade500,
                              ),
                            ),
                            const Spacer(),
                            if (_selectedDate != null)
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedDate = null;
                                  });
                                },
                                icon: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: Colors.grey.shade500,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Time Picker
              Container(
                margin: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Due Time (Optional)",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    GestureDetector(
                      onTap: _selectTime,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 20,
                              color: Colors.orange.shade700,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _selectedTime != null
                                  ? _selectedTime!.format(context)
                                  : "Select due time",
                              style: TextStyle(
                                fontSize: 14,
                                color: _selectedTime != null
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade500,
                              ),
                            ),
                            const Spacer(),
                            if (_selectedTime != null)
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedTime = null;
                                  });
                                },
                                icon: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: Colors.grey.shade500,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: CommonButton(
                      title: "Cancel",
                      onPressed: () => Get.back(),
                      backgroundColor: Colors.grey.shade200,
                      textColor: Colors.grey.shade700,
                      height: 50,
                      borderRadius: 12,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CommonButton(
                      title: _isLoading ? "Creating..." : "Create Task",
                      onPressed: _isLoading ? null : _validationData,
                      backgroundColor: Colors.orange,
                      textColor: Colors.white,
                      height: 50,
                      borderRadius: 12,
                      isLoading: _isLoading,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
