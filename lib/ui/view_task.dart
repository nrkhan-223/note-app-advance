import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:note_app_advance/ui/widgets/button.dart';

import '../consts.dart';
import 'edit_task.dart';

class ViewTask extends StatelessWidget {
  final String? title;
  final String? note;
  final String? date;

  const ViewTask({
    super.key,
    required this.title,
    required this.date,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Get.isDarkMode;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          title ?? "Task Details",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.orange,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () {
              _showOptionsMenu(context);
            },
            icon: const Icon(Icons.more_vert, color: Colors.white),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Header Section with gradient
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.orange.shade400,
                    Colors.orange.shade700,
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(80),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.assignment_turned_in,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  Text(
                    "Task Details",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Subtitle
                  Text(
                    "Here's your task information",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withAlpha(200),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),

            // Task Content Card
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Title Section
                    _buildInfoCard(
                      icon: Icons.title,
                      iconColor: Colors.orange,
                      label: "TITLE",
                      value: title ?? "No title provided",
                      valueStyle: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.grey.shade800,
                      ),
                    ),

                    Divider(
                      height: 1,
                      color: Colors.grey.shade200,
                      indent: 20,
                      endIndent: 20,
                    ),

                    // Description Section
                    _buildInfoCard(
                      icon: Icons.description,
                      iconColor: Colors.blue,
                      label: "DESCRIPTION",
                      value: note ?? "No description provided",
                      valueStyle: TextStyle(
                        fontSize: 16,
                        color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),

                    Divider(
                      height: 1,
                      color: Colors.grey.shade200,
                      indent: 20,
                      endIndent: 20,
                    ),

                    // Date Section
                    _buildInfoCard(
                      icon: Icons.calendar_today,
                      iconColor: Colors.green,
                      label: "DATE & TIME",
                      value: date ?? "No date set",
                      valueStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isDarkMode ? Colors.white : Colors.grey.shade800,
                      ),
                      trailing: date != null
                          ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(50),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getRelativeDate(date!),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                          : null,
                    ),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  // Edit Button
                  CommonButton(
                    title: "Edit Task",
                    onPressed: () {
                      Get.to(
                            () => EditTask(
                          id: null, // You might need to pass the task ID
                          title: title,
                          desc: note,
                        ),
                      );
                    },
                    backgroundColor: Colors.blue,
                    textColor: Colors.white,
                    width: double.infinity,
                    height: 50,
                    borderRadius: 12,
                    icon: const Icon(Icons.edit, size: 20, color: Colors.white),
                  ),
                  

                  const SizedBox(height: 12),

                  // Close Button
                  CommonButton(
                    title: "Close",
                    onPressed: () => Get.back(),
                    backgroundColor: Colors.grey.shade200,
                    textColor: Colors.grey.shade700,
                    width: double.infinity,
                    height: 50,
                    borderRadius: 12,
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required TextStyle valueStyle,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(50),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      value,
                      style: valueStyle,
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ],
      ),
    );
  }

  String _getRelativeDate(String dateString) {
    try {
      // Parse the date string (assuming format like "2024-01-15" or "2024-01-15 at 14:30")
      DateTime taskDate;
      if (dateString.contains(' at ')) {
        taskDate = DateTime.parse(dateString.split(' at ')[0]);
      } else {
        taskDate = DateTime.parse(dateString.split(' ')[0]);
      }

      final now = DateTime.now();
      final difference = taskDate.difference(now).inDays;

      if (difference == 0) {
        return "Today";
      } else if (difference == 1) {
        return "Tomorrow";
      } else if (difference == -1) {
        return "Yesterday";
      } else if (difference > 0 && difference < 7) {
        return "In $difference days";
      } else if (difference < 0 && difference > -7) {
        return "${-difference} days ago";
      } else {
        return "";
      }
    } catch (e) {
      return "";
    }
  }

  void _showOptionsMenu(BuildContext context) {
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

            ListTile(
              leading: Icon(Icons.copy, color: Colors.blue),
              title: const Text("Copy Title"),
              onTap: () {
                Get.back();
                _copyToClipboard(title ?? "");
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            ListTile(
              leading: Icon(Icons.description, color: Colors.green),
              title: const Text("Copy Description"),
              onTap: () {
                Get.back();
                _copyToClipboard(note ?? "");
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            

            const SizedBox(height: 8),

            CommonButton(
              title: "Close",
              onPressed: () => Get.back(),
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


  void _copyToClipboard(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));

      if (Get.context != null) {
        VxToast.show(
          Get.context!,
          msg: "Copied to clipboard!",
          bgColor: Colors.green,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      print("Copy error: $e");
    }
  }

  
}