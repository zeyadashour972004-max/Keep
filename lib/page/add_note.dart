import 'dart:ffi';
import 'dart:ui';
import 'dart:io'; // يتيح عرض الصورة من مسار ملفها.
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:keep/const/const.dart';
import 'package:keep/model/notes_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keep/widget/ui/add_image_bottone.dart';
import 'package:keep/widget/text_form.dart';
import 'package:keep/widget/ui/add_color.dart';
import 'package:keep/widget/ui/add_task.dart';
import 'package:keep/widget/ui/categore.dart'; // يستورد ويدجت الألوان.
// أدوات Flutter لبناء الصفحة والكارت والحقول والأزرار.

class AddNotePage extends StatefulWidget {
  // الصفحة تحتاج حالة لأن اختيار اللون هيغيّر لون الكارت.

  const AddNotePage({super.key});

  static String id = '/AddNotePage';
  // اسم المسار الذي يستخدمه زر الإضافة.

  @override
  State<AddNotePage> createState() => _AddNotePageState();
  // ينشئ الجزء الذي يحتفظ بلون الكارت المختار.
}

class _AddNotePageState extends State<AddNotePage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>(); // مفتاح نستخدمه للتحقق من الفورم وحفظ قيمه.

  String? selectcategory; // يحتفظ بالتصنيف الذي اختاره المستخدم مؤقتًا داخل الصفحة.
  //  itempulder عملت داله بتستقبل 
  void _onChangedcategory(String category) {
    setState(() {
      selectcategory = category;
    });
  }

  String? title; // متغير سيحمل المحتوى بعد حفظ الفورم.

  String? content;
  List<TaskModel> taskItems = []; // تستقبل قائمة المهام من TaskListWidget.
  Color selectedColor = const Color.fromARGB(255, 245, 221, 157);
  // اللون الذي يبدأ به الكارت.
  // متغير بيعمل داله اختيار للصوره من التلفون
  final ImagePicker picker = ImagePicker();
  String? imagepathe;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      // يجعل ترتيب عناصر الصفحة من اليمين لليسار.
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 234, 243, 247),

        // خلفية الصفحة خارج الكارت.
        appBar: AppBar(
          backgroundColor: backrondcolorApp,
          title: const Text('ملاحظة'),
          // عنوان صفحة إضافة الملاحظة.
        ),

        body: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              // يمنع الكارت من أن يصبح عريضًا جدًا على الشاشات الكبيرة.
              constraints: BoxConstraints(maxWidth: 750),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  // لون الكارت يتغير عند اختيار ثيم.
                  color: selectedColor,

                  shape: RoundedRectangleBorder(
                    // يجعل زوايا الكارت مستديرة.
                    borderRadius: BorderRadiusGeometry.circular(16),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(8),

                    child: Form(
                      // يربط الحقول بالمفتاح عشان نتحقق منها ونحفظها.
                      key: formKey,
                      child: Column(
                        // يجعل ارتفاع الكارت مناسبًا لمحتواه.
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (imagepathe != null) ...[
                            // يعرض المعاينة فقط بعد اختيار صورة.
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8), // يجعل زوايا الصورة مستديرة.
                              child: Image.file(
                                File(imagepathe!), // يفتح ملف الصورة من المسار المحفوظ.
                                width: double.infinity, // يجعل الصورة بعرض الكارت.
                                height: 150, // يحدد ارتفاع المعاينة.
                                fit: BoxFit.cover, // يملأ المساحة بالصورة ويقص الزيادة.
                              ),
                            ),
                          ],

                          TextFormFieldWidget(
                            maxLines: 1,
                            hintText: 'العنوان',
                            validator: (value) {
                              // بيتحقق من ان العنوان مش فاضي
                              if (value == null || value.trim().isEmpty) {
                                return 'ادخل العنوان';
                              }
                              return null;
                            },
                            onSaved: (value) {
                              title = value?.trim();
                            },
                          ),
                          // خط فاصل بين العنوان والمحتوى.
                          Divider(height: 1),

                          TaskListWidget(
                            onTasksChanged: (tasks) {
                              taskItems = tasks; // تحتفظ الصفحة بآخر قائمة لتضيفها إلى NoteModel عند الحفظ.
                            },
                          ),
                          Row(
                            children: [
                              CategoryButton(// زر اضافه التصنيف
                                categorycelect: _onChangedcategory,),
                              AddImageBottone(
                                // يستقبل مسار الصورة ويحفظه في الصفحة، ثم يحدّث الواجهة.
                                AddImage: (Path) => setState(() => (imagepathe = Path)),
                              ),
                              // يعرض ويدجت اختيار اللون.
                              AddColor(
                                colorselect: (Color) {
                                  // يستقبل اللون الذي اختاره المستخدم.
                                  setState(() {
                                    selectedColor = Color;
                                  });
                                },
                              ),
                              Spacer(flex: 1),
                              TextButton(
                                onPressed: () {
                                  // يتأكد إن حقول العنوان والمحتوى سليمة
                                  if (formKey.currentState!.validate()) {
                                    // يشغّل onSaved ويحفظ القيم مؤقتًا في title وcontent.
                                    formKey.currentState!.save();

                                    final savedTasks = taskItems
                                        .where((task) => task.text.trim().isNotEmpty)
                                        .toList(); // يستبعد سطور المهام الفارغة.

                                    final NoteModel notes = NoteModel(
                                      category: selectcategory,// يمرر التصنيف المختار للموديل.
                                      
                                      title: title!, // العنوان المحفوظ من الفورم.
                                      content: savedTasks
                                          .map((task) => task.text.trim())
                                          .join('\n'), // يجمع نصوص المهام مؤقتًا في content.
                                      color: selectedColor.value, // اللون المختار.
                                      image: imagepathe, // مسار الصورة إن وُجدت.
                                      tasks: savedTasks, // يحفظ المهام وحالة مربعاتها.
                                    );
                                    Navigator.pop(context, notes);
                                  }
                                },
                                // النص الذي يظهر على الزر.
                                child: const Text('حفظ'),
                              ),

                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  // يرجع إلى صفحة الملاحظات.
                                },
                                child: Text('إغلاق'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
