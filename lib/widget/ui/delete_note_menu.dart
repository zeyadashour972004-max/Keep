import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class DeleteNoteMenu extends StatelessWidget {
  const DeleteNoteMenu({
    super.key,
    required this.child,
    required this.onDelete,
  });

  // الكارت الذي ستلفه هذه الويدجت وتستقبل الضغط المطوّل عليه.
  final Widget child;
  // دالة يرسلها الأب لتنفيذ الحذف في المكان الذي يملك قائمة الملاحظات.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // عند الضغط المطوّل نعرض قائمة الحذف قرب مكان الضغط.
      onLongPressStart: (details) async {
        // مساحة الشاشة التي ستظهر فوقها القائمة.
        final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
        // نحول مكان الضغط إلى إحداثيات داخل مساحة القائمة.
        final Offset position = overlay.globalToLocal(details.globalPosition);
        // نعرض القائمة وننتظر اختيار المستخدم.
        final action = await showMenu<String>(
          context: context,
          // يحدد مكان القائمة نسبةً إلى حواف الشاشة.
          position: RelativeRect.fromLTRB(
            position.dx,
            position.dy,
            overlay.size.width - position.dx,
            overlay.size.height - position.dy,
          ),
          // خيار الحذف الذي يظهر داخل القائمة.
          items: const [
            PopupMenuItem(
              value: 'delet',
              child: Center(
                child: Row(
                  children: [
                    Icon(CupertinoIcons.delete, color: Colors.red),
                    Text(
                      'delet',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

        // إذا اختار المستخدم الحذف، ننفذ الدالة التي وصلتنا من الصفحة.
        if (action == 'delet') {
          onDelete();
        }
      },
      child: child,
    );
  }
}

