import 'package:flutter/material.dart';
import 'package:keep/const/const.dart';

// زر يعرض التصنيفات ويرسل الاختيار للصفحة التي استدعته.
class CategoryButton extends StatelessWidget {
  const CategoryButton({super.key, required this.categorycelect});
  // دالة تستقبل اسم التصنيف الذي اختاره المستخدم.
  final Function(String) categorycelect;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton(
      icon: Icon(Icons.label_outline),
      tooltip: 'إضافه تصنيف',
      // تُستدعى عند اختيار المستخدم لأحد التصنيفات.
      onSelected: categorycelect,

      // يحوّل أسماء القائمة إلى خيارات تظهر للمستخدم.
      itemBuilder: (context) {
        // استدعيت التصنيفات وعملتهم في متغير
        return notecategores.map((category) {
          return PopupMenuItem(
            value: category,
             child: Text(category));
        }).toList();
      },
    );
  }
}
