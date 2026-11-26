import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:keep/const/const.dart';
import 'package:keep/model/notes_model.dart';
import 'package:keep/page/add_note.dart';
import 'package:keep/page/note_details_page.dart';
import 'package:keep/widget/new_index.dart';
import 'package:keep/widget/serch_appbar.dart';
import 'package:keep/widget/ui/delete_note_menu.dart';
import 'package:keep/widget/note_card.dart';
// نحتاج Hive للوصول إلى صندوق الملاحظات.
import 'package:hive_ce_flutter/hive_flutter.dart';

class KeppPage extends StatefulWidget {
  const KeppPage({super.key});
  // اسم مسار شاشة الملاحظات.
  static String id = '/KeepPage';

  @override
  State<KeppPage> createState() => _KeppPageState();
}

class _KeppPageState extends State<KeppPage> {
  // يحتفظ بالنص الذي يكتبه المستخدم في حقل البحث.
  String searchQuery = '';

  // ننشئ قائمة ملاحظات ونخزن بياناتها فيها.
  final List<NoteModel> notes = [];

  // نصل إلى صندوق الملاحظات الذي فتحناه في main.dart.
  final notesBox = Hive.box<NoteModel>('noteBox');
  @override
  void initState() {
    super.initState();
    // نضيف الملاحظات المحفوظة إلى القائمة عند فتح الصفحة.
    notes.addAll(notesBox.values);
  }

  // عملت داله مهمتها تحفظ القوائم
  Future<void> saveNote() async {
    // نفرّغ الصندوق قبل كتابة القائمة بترتيبها الحالي.
    await notesBox.clear();

    // نحفظ كل ملاحظة برقم ترتيبها كمفتاح.
    for (int i = 0; i < notes.length; i++) {
      await notesBox.put(i, notes[i]);
    }
  }

  // داله تحريك الويدجيت من مكانها
  void moveNote(int oldIndex, int newIndex) {
    // تستقبل مكان الكارت الحالي ومكانه الجديد.
    if (oldIndex == newIndex) return; // لو مكانه ما اتغيرش، مفيش حاجة نعملها.
    setState(() {
      // تخبر Flutter إن ترتيب القائمة اتغير ولازم الواجهة تتحدث.
      final NoteModel movedNote = notes.removeAt(oldIndex); // تشيل الكارت من مكانه القديم.
      notes.insert(newIndex, movedNote); // تحطه في المكان الجديد.
    });
    // نحفظ القائمة بعد تغيير ترتيبها.
    saveNote();
  }

  // يفتح صفحة التعديل وينتظر الملاحظة التي ترجع بعد الحفظ.
  Future<void> openNote(int index) async {
    final updatedNote = await Navigator.push<NoteModel>(
      context,
      MaterialPageRoute(builder: (context) => NoteDetailsPage(noteModel: notes[index])),
    );

    // نرجع بدون تغيير إذا لم يحفظ المستخدم أو أُغلقت الصفحة.
    if (updatedNote == null || !mounted) return;

    setState(() {
      notes[index] = updatedNote;
    });

    // نحفظ الملاحظة المعدلة في Hive.
    await saveNote();
  }

  @override
  Widget build(BuildContext context) {
    // ننظف كلمة البحث ونحولها لحروف صغيرة لتسهيل المقارنة.
    final query = searchQuery.trim().toLowerCase();

    // نعرض الملاحظات التي يظهر البحث في عنوانها أو محتواها.
    final filteredNotes = notes.where((note) {
      return '${note.title} ${note.content}'.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 234, 243, 247),
      appBar: AppBar(
        elevation: 8,
        scrolledUnderElevation: 8,
        shadowColor: Colors.black26,
        backgroundColor: backrondcolorApp,
        title: Row(
          mainAxisSize: MainAxisSize.min,

          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/image/keep_logo_transparent.png', height: 50, width: 50, fit: BoxFit.contain),
            ),
            SizedBox(width: 4,),
            const Text('KEEP', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          SerchAppbar(
            // يجعل نص البحث في منتصف الحقل.
            textAlign: TextAlign.center,
            onSearchChanged: ((value) {
              setState(() {
                searchQuery = value;
              });
            }),
          ),
          SizedBox(width: 12),
        ],
      ),
      

      // ينشئ زرًا عائمًا فوق الشاشة.
      floatingActionButton: FloatingActionButton(
        backgroundColor: backrondcolorApp,
        tooltip: 'اضافه قائمه',
        onPressed: () async {
          // يفتح صفحة الإضافة وينتظر الملاحظة التي سترجع منها.
          final newNote = await Navigator.pushNamed(context, AddNotePage.id);
          // لو لم ترجع صفحة الإضافة بملاحظة، لا نضيف شيئًا للقائمة.
          if (newNote is! NoteModel) return;

          setState(() {
            // يضيف الملاحظة للقائمة ويعيد بناء الشاشة.
            notes.add(newNote);
          });
          // نحفظ الملاحظات بعد إضافة الملاحظة الجديدة
          await saveNote();
        },
        child: const Icon(Icons.add),
      ),
      
      body: notes.isEmpty
          ? const Center(child: Text('مفيش ملاحظات حاليا'))
          // يعرض الملاحظات في عمودين، ويجعل ارتفاع كل كارت مناسبًا لمحتواه.
          : Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            child: MasonryGridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                itemCount: filteredNotes.length,
                itemBuilder: (context, index) {
                  // نختار الملاحظة التي سيعرضها هذا الكارت حسب رقمها.
                  final NoteModel currentNote = filteredNotes[index];
            
                  // نلف الكارت بويدجت الحذف ونرسل لها دالة الحذف.
                  return Directionality(
                    textDirection: TextDirection.rtl,
                    child: NewIndexCard(
                      index: index,
                      onMove: moveNote,
                      child: DeleteNoteMenu(
                        onDelete: () {
                          setState(() {
                            notes.removeAt(index);
                          });
                          // نحفظ القائمة بعد حذف الملاحظة.
                          saveNote();
                        },
                                
                        child: NoteCard(
                          noteModel: currentNote,
                          onTap: () => openNote(index),
                          ontaskchange: (index, isDone) {
                            setState(() {
                              currentNote.tasks[index].isDone = isDone;
                            });
                                
                            // نحفظ القائمة بعد تغيير حالة المهمة.
                            saveNote();
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
          ),
    );
  }
}
