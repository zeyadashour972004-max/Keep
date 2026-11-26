// نستورد أدوات تعريف البيانات التي سيحفظها Hive.
import 'package:hive_ce/hive.dart';

// يربط ملف الموديل بالملف الذي سيولده Hive.
part 'notes_model.g.dart';

// ترقيم كل كلاس وحدو للحفظ
@HiveType(typeId: 0)
class TaskModel {
  // يمثل مهمة واحدة داخل قائمة المهام.
  TaskModel({required this.text, this.isDone = false});
  // بعمل عمليه ترقيم للمتغيرات

  @HiveField(0)
  String text; // نص المهمة.
  @HiveField(1)
  bool isDone; // حالة اكتمال المهمة.
}

@HiveType(typeId: 1)
class NoteModel {
  // يمثل ملاحظة عادية أو قائمة مهام.

  @HiveField(0) //  كل متغير ليه مفتاح خاص بيه
  final String title; // عنوان الملاحظة.
  @HiveField(1)
  final String content; // محتوى الملاحظة.
  @HiveField(2)
  final String? image; // مسار الصورة، وهو اختياري.
  @HiveField(3)
  final int color; // لون الملاحظة.
  @HiveField(4)
  final List<TaskModel> tasks; // مهام الملاحظة، وقد تكون القائمة فارغة.
  @HiveField(5)
  final String? category;

  NoteModel({
    required this.title, // لازم نحدد العنوان عند إنشاء الملاحظة.
    required this.content, // لازم نحدد المحتوى عند إنشائها.
    required this.color, // لازم نحدد لونها.
    this.image, // الصورة اختيارية، وقيمتها الافتراضية null.

    this.tasks = const [],
     this.category,

    // تبدأ من غير مهام.
  });
}
