import 'dart:io';

import 'package:flutter/material.dart';
import 'package:keep/model/notes_model.dart';
import 'package:keep/widget/ui/add_color.dart';
import 'package:keep/widget/ui/categore.dart';

// تعرض صفحة تعديل بيانات الملاحظة.
class NoteDetailsPage extends StatefulWidget {
  const NoteDetailsPage({super.key, required this.noteModel});

  // الملاحظة التي اختارها المستخدم لتعديلها.
  final NoteModel noteModel;

  @override
  State<NoteDetailsPage> createState() => _NoteDetailsPageState();
}

class _NoteDetailsPageState extends State<NoteDetailsPage> {
  // يربط حقل العنوان بعنوان الملاحظة الحالي.
  late final TextEditingController titleController;

  // نسخة من المهام حتى لا نغيّر الملاحظة الأصلية قبل الحفظ.
  late final List<TaskModel> tasks;

  // نقطة تركيز مستقلة لكل حقل مهمة.
  late final List<FocusNode> taskFocusNodes;

  // القيم التي يختارها المستخدم أثناء التعديل.
  late Color selectedColor;
  String? selectedCategory;

  // يجهز القيم الحالية للملاحظة عند فتح الصفحة.
  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.noteModel.title);

    // ننسخ المهام حتى تكون التعديلات مؤقتة إلى أن يضغط المستخدم حفظ.
    tasks = widget.noteModel.tasks
        .map((task) => TaskModel(text: task.text, isDone: task.isDone))
        .toList();

    // ينشئ نقطة تركيز لكل حقل مهمة موجود.
    taskFocusNodes = List.generate(tasks.length, (_) => FocusNode());

    selectedColor = Color(widget.noteModel.color);
    selectedCategory = widget.noteModel.category;
  }

  // يحرر المتحكم ونقاط التركيز عند إغلاق صفحة التعديل.
  @override
  void dispose() {
    titleController.dispose();

    for (final focusNode in taskFocusNodes) {
      focusNode.dispose();
    }

    super.dispose();
  }

  // يضيف مهمة بعد السطر الحالي وينقل المؤشر إلى حقلها.
  void _addTaskAfter(int index) {
    final newFocusNode = FocusNode();

    setState(() {
      tasks.insert(index + 1, TaskModel(text: ''));
      taskFocusNodes.insert(index + 1, newFocusNode);
    });

    // ننتظر ظهور الحقل الجديد قبل نقل المؤشر إليه.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      newFocusNode.requestFocus();
    });
  }

  // يحذف المهمة ونقطة التركيز التابعة لحقلها.
  void _deleteTask(int index) {
    setState(() {
      taskFocusNodes[index].dispose();
      taskFocusNodes.removeAt(index);
      tasks.removeAt(index);
    });
  }

  // يحفظ التعديلات ويرجع الملاحظة إلى الصفحة الرئيسية.
  void _saveNote() {
    // نتجاهل المهام الفارغة عند الحفظ.
    final savedTasks = tasks
        .where((task) => task.text.trim().isNotEmpty)
        .toList();

    // نحافظ على محتوى الملاحظة العادية، ونحدّث محتوى ملاحظات المهام.
    final noteContent = widget.noteModel.tasks.isEmpty
        ? widget.noteModel.content
        : savedTasks.map((task) => task.text.trim()).join('\n');

    // ننشئ ملاحظة محدثة ونحتفظ بالصورة الأصلية.
    final updatedNote = NoteModel(
      title: titleController.text.trim(),
      content: noteContent,
      color: selectedColor.value,
      image: widget.noteModel.image,
      tasks: savedTasks,
      category: selectedCategory,
    );

    Navigator.pop(context, updatedNote);
  }

  // يحفظ التصنيف الذي اختاره المستخدم داخل حالة الصفحة.
  void _selectCategory(String category) {
    setState(() {
      selectedCategory = category;
    });
  }

  // يحفظ اللون الذي اختاره المستخدم ويحدث خلفية الصفحة.
  void _selectColor(Color color) {
    setState(() {
      selectedColor = color;
    });
  }

  // يعرض صورة الملاحظة الحالية.
  Widget _buildImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        File(widget.noteModel.image!),
        height: 180,
        fit: BoxFit.cover,
      ),
    );
  }

  // يبني حقل تعديل عنوان الملاحظة.
  Widget _buildTitleField() {
    return TextField(
      controller: titleController,
      decoration: const InputDecoration(
        hintText: 'العنوان',
        border: InputBorder.none,
      ),
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
    );
  }

  // يبني صف مهمة مع مربع إنجاز وحقل نص وزر حذف.
  Widget _buildTaskRow(int index) {
    final task = tasks[index];

    return Row(
      children: [
        Checkbox(
          value: task.isDone,
          onChanged: (value) {
            setState(() {
              task.isDone = value ?? false;
            });
          },
        ),
        Expanded(
          child: TextFormField(
            key: ObjectKey(task),
            focusNode: taskFocusNodes[index],
            initialValue: task.text,
            textInputAction: TextInputAction.next,

            // عند الضغط على Enter نضيف مهمة بعدها ونركز حقلها.
            onFieldSubmitted: (_) => _addTaskAfter(index),

            // يحفظ النص الجديد في نسخة المهمة.
            onChanged: (value) {
              task.text = value;
            },
            decoration: const InputDecoration(
              hintText: 'اكتب المهمة',
              border: InputBorder.none,
            ),
            style: TextStyle(
              decoration: task.isDone
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
        ),
        IconButton(
          tooltip: 'حذف المهمة',
          onPressed: () => _deleteTask(index),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  // يبني أدوات تغيير التصنيف واللون.
  Widget _buildCategoryAndColorControls() {
    return Row(
      children: [
        Card(
          surfaceTintColor: Colors.transparent,
          color: Colors.white.withOpacity(0.45),
          elevation: 0,
          child: Row(
            children: [
              CategoryButton(categorycelect: _selectCategory),
              if (selectedCategory != null) Text(selectedCategory!),
            ],
          ),
        ),
        const Spacer(),
        AddColor(colorselect: _selectColor),
      ],
    );
  }

  // يعرض المهام وزر إضافة مهمة جديدة.
  Widget _buildTasks() {
    return Column(
      children: [
        for (int index = 0; index < tasks.length; index++) _buildTaskRow(index),
        TextButton.icon(
          onPressed: () => _addTaskAfter(tasks.length - 1),
          icon: const Icon(Icons.add),
          label: const Text('إضافة مهمة'),
        ),
      ],
    );
  }

  // يبني صفحة التعديل ويرتب أجزاءها من أعلى لأسفل.
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: selectedColor,
        appBar: AppBar(
          backgroundColor: selectedColor,
          title: const Text('تعديل الملاحظة'),
          actions: [
            // يحفظ التعديلات ويرجع إلى الصفحة الرئيسية.
            IconButton(
              onPressed: _saveNote,
              tooltip: 'حفظ',
              icon: const Icon(Icons.save_outlined),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // يعرض صورة الملاحظة إذا كانت موجودة.
                    if (widget.noteModel.image != null) ...[
                      _buildImage(),
                      const SizedBox(height: 12),
                    ],

                    // حقل تعديل العنوان.
                    _buildTitleField(),
                    const Divider(),

                    // أدوات تغيير التصنيف واللون تحت العنوان.
                    _buildCategoryAndColorControls(),

                    // قائمة المهام وزر إضافة مهمة.
                    _buildTasks(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
