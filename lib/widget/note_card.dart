import 'dart:io';

import 'package:flutter/material.dart';
import 'package:keep/model/notes_model.dart';

// كارت مستقل لعرض بيانات الملاحظة في الصفحة الرئيسية.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.noteModel,
    required this.ontaskchange,
    required this.onTap,
  });

  // البيانات التي ستظهر داخل الكارت.
  final NoteModel noteModel;

  // ترسل رقم المهمة وحالتها الجديدة للصفحة الرئيسية.
  final void Function(int index, bool isDone) ontaskchange;

  // تفتح صفحة التعديل عند الضغط على الكارت.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(1),
      color: Color(noteModel.color),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (noteModel.image != null) ...[
                // يعرض صورة الملاحظة أعلى الكارت.
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(noteModel.image!),
                    width: double.infinity,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // يعرض عنوان الملاحظة.
              Text(
                noteModel.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // نعرض المهام إذا كانت الملاحظة تحتوي عليها.
              if (noteModel.tasks.isNotEmpty) ...[
                for (int i = 0; i < noteModel.tasks.length; i++)
                  Row(
                    children: [
                      Checkbox(
                        value: noteModel.tasks[i].isDone,

                        // نرسل حالة المهمة الجديدة للصفحة الرئيسية.
                        onChanged: (value) {
                          ontaskchange(i, value ?? false);
                        },
                      ),
                      Expanded(
                        child: Text(
                          noteModel.tasks[i].text,

                          // نشطب نص المهمة عندما تكتمل.
                          style: TextStyle(
                            decoration: noteModel.tasks[i].isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                      ),
                    ],
                  ),
              ] else
                // يعرض محتوى الملاحظة العادية.
                Text(noteModel.content),

            // يعرض التصنيف أسفل الكارت من جهة اليمين إذا كان موجودًا.
            if(noteModel.category != null && noteModel.category!.isNotEmpty)
              Align(
                alignment:Alignment.centerRight,
                child: Card(
                  //يمنع طبقة اللون الافتراضية للـ`Card`،
                  surfaceTintColor: Colors.transparent,
                  color: Colors.white.withOpacity(0.45),
                  elevation: 0,
                  margin: EdgeInsets.all(8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)
                  ),
                  child: Padding(padding: EdgeInsets.symmetric(horizontal: 8,vertical: 8),
                  child: Text(noteModel.category!),),
                ),
                //علامة ! بعد category بتقول لـDart إن القيمة موجودة هنا؛ لأننا تحققنا منها في شرط if
                )
            
            ],
          ),
        ),
      ),
    );
  }
}
