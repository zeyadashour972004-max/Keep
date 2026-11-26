import 'package:flutter/material.dart';

class TextFormFieldWidget extends StatelessWidget {
  TextFormFieldWidget({
    Key? key,
    this.textAlign = TextAlign.start,
    required this.hintText,
    required this.maxLines,
    this.validator,
    this.onSaved,
    // تستقبل كل تغيير في النص، مثل كتابة كلمة البحث.
    this.onChanged,
    this.decoration,
  }) : super(key: key);

  // المحاذاة الافتراضية للحقول تظل كما هي.
  final TextAlign textAlign;
  
  // النص اللي يظهر على الحقل.
  final String hintText;

  // عدد أسطر الإدخال.
  final dynamic maxLines;
  // دالة اختيارية تتحقق من القيمة.
  final String? Function(String?)? validator;
  // دالة اختيارية تحفظ القيمة بعد التحقق.
  final Function(String?)? onSaved;
  // دالة اختيارية يستدعيها الحقل عند تغيير النص.
  final ValueChanged<String>? onChanged;

  // يسمح للويدجت التي تستخدم الحقل بتحديد شكل خاص له.
  final InputDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      maxLines: maxLines,

      // نستخدم الشكل المرسل، أو الشكل الافتراضي لو مفيش شكل مخصص.
      decoration: decoration ?? InputDecoration(hintText: hintText),
      validator: validator,
      onSaved: onSaved,
      // نمرر التغيير للويدجت التي تستخدم الحقل.
      onChanged: onChanged,
      // يطبق المحاذاة التي اختارتها الويدجت المستخدمة للحقل.
      textAlign: textAlign,
    );
  }
}


