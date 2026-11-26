import 'package:flutter/material.dart';
import 'package:keep/model/notes_model.dart';

class TaskListWidget extends StatefulWidget {
  const TaskListWidget({super.key, required this.onTasksChanged});

  final ValueChanged<List<TaskModel>> onTasksChanged;

  @override
  State<TaskListWidget> createState() => _TaskListWidgetState();
}

class _TaskListWidgetState extends State<TaskListWidget> {
  final List<TaskModel> tasks = [TaskModel(text: '')];

  // نحتفظ بنقطة تركيز لكل حقل حتى نقدر نضع المؤشر في السطر الجديد.
  final List<FocusNode> taskFocusNodes = [FocusNode()];

  // نرسل نسخة محدثة من المهام إلى AddNotePage لكي تحفظها مع الملاحظة.
  void sendTasksToPage() {
    widget.onTasksChanged(List<TaskModel>.of(tasks));
  }

  // نضيف سطرًا فارغًا ثم نوجّه المؤشر إليه بعد ظهوره على الشاشة.
  void addTask() {
    final FocusNode newFocusNode = FocusNode();

    setState(() {
      tasks.add(TaskModel(text: ''));
      taskFocusNodes.add(newFocusNode);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      newFocusNode.requestFocus();
    });

    sendTasksToPage();
  }

  // نحذف المهمة ونقطة التركيز المرتبطة بها، ونبقي سطرًا فارغًا على الأقل.
  void deleteTask(int index) {
    taskFocusNodes[index].dispose();

    setState(() {
      tasks.removeAt(index);
      taskFocusNodes.removeAt(index);

      if (tasks.isEmpty) {
        tasks.add(TaskModel(text: ''));
        taskFocusNodes.add(FocusNode());
      }
    });

    sendTasksToPage();
  }

  // ننظف نقاط التركيز عند إغلاق الويدجت.
  @override
  void dispose() {
    for (final FocusNode focusNode in taskFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(tasks.length, (index) {
          final TaskModel task = tasks[index];

          return Row(
            key: ObjectKey(task),
            children: [
              Checkbox(
                value: task.isDone,
                onChanged: (value) {
                  // نحدث حالة المهمة ونرسلها للصفحة حتى تُحفظ.
                  setState(() {
                    task.isDone = value ?? false;
                  });
                  sendTasksToPage();
                },
              ),
              Expanded(
                child: TextFormField(
                  key: ObjectKey(task),
                  focusNode: taskFocusNodes[index],
                  initialValue: task.text,
                  decoration: const InputDecoration(
                    hintText: 'إضافة مهمة', border: InputBorder.none),

                    
                  textInputAction: TextInputAction.next,

                  // عند الضغط على Enter، يضيف مهمة جديدة وينقل المؤشر لحقلها.
                  onFieldSubmitted: (_) {
                    addTask();
                  },
                  style: TextStyle(
                    decoration: task.isDone ? TextDecoration.lineThrough : TextDecoration.none,
                    color: task.isDone ? Colors.grey : null,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'اكتب المهمة';
                    }
                    return null;
                  },
                  onChanged: (text) {
                    // نحفظ النص المكتوب في بيانات المهمة ونرسله للصفحة.
                    task.text = text;
                    sendTasksToPage();
                  },
                ),
              ),
              IconButton(icon: const Icon(Icons.close), tooltip: 'حذف المهمة', onPressed: () => deleteTask(index)),
            ],
          );
        }),
        TextButton.icon(onPressed: addTask, icon: const Icon(Icons.add), label: const Text('إضافة مهمة')),
      ],
    );
  }
}
