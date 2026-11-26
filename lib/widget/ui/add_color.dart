import 'package:flutter/material.dart';
import 'package:keep/const/const.dart';

class AddColor extends StatelessWidget {
  const AddColor({super.key, required this.colorselect});
  final ValueChanged<Color> colorselect;



  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Color>(
      // قائمة صغيرة لاختيار لون.
      tooltip: 'تغيير اللون', // النص الذي يظهر عند الضغط المطوّل على الأيقونة.
      onSelected: colorselect, // ترسل اللون المختار إلى الصفحة.
      itemBuilder: (context) {
        // تنشئ عناصر القائمة من قائمة الألوان.
        return noteColors.map((color) {
          // تمر على كل لون لإنشاء خيار له.
          return PopupMenuItem<Color>(
            // خيار واحد داخل القائمة.
            value: color, // اللون الذي يرجع عند اختيار هذا الخيار.
            child: CircleAvatar(backgroundColor: color), // دائرة تعرض اللون للمستخدم.
          ); // نهاية خيار اللون.
        }).toList(); // تحويل الخيارات إلى قائمة لعرضها.
      }, // نهاية إنشاء عناصر القائمة.
      icon: const Icon(Icons.palette_outlined), // أيقونة لوحة الألوان.
    );
  }
}
