import 'package:flutter/material.dart';
import 'package:keep/page/add_note.dart';
import 'package:keep/page/home_page.dart';
import 'package:keep/page/kepp_page.dart';
// نستورد أدوات تهيئة Hive في Flutter وفتح الصناديق.
import 'package:hive_ce_flutter/hive_flutter.dart';

// نستورد الموديلات والمحوّلات التي ولّدها Hive.
import 'package:keep/model/notes_model.dart';

// نجعل main غير متزامنة حتى ننتظر تجهيز Hive قبل تشغيل التطبيق.
Future<void> main() async {
  // نجهز Flutter قبل تنفيذ العمليات غير المتزامنة.
  WidgetsFlutterBinding.ensureInitialized();
  // نجهز Hive لاستخدامه داخل تطبيق Flutter.
  await Hive.initFlutter();
  // نسجل المحوّل الذي يحفظ ويقرأ المهام.
  Hive.registerAdapter(TaskModelAdapter());
  // نسجل المحوّل الذي يحفظ ويقرأ الملاحظات.
  Hive.registerAdapter(NoteModelAdapter());
  // نفتح صندوقًا اسمه noteBox لتخزين الملاحظات.
  await Hive.openBox<NoteModel>('noteBox');
  runApp(KeepApp());
}

class KeepApp extends StatelessWidget {
  const KeepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // الصفحة التي تفتح أولًا عند تشغيل التطبيق.
      home: const HomePage(),
      // يسجل أسماء المسارات ويربط كل مسار بالصفحة التي تفتحه.
      routes: {KeppPage.id: (context) => const HomePage(), AddNotePage.id: (context) => AddNotePage()},
    );
  }
}
