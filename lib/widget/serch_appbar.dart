import 'package:flutter/material.dart';
import 'package:keep/widget/text_form.dart';

class SerchAppbar extends StatelessWidget {
  const SerchAppbar({super.key, required this.onSearchChanged, this.textAlign});

  // ترسل النص المكتوب إلى الصفحة الرئيسية لتصفية الملاحظات.
  final ValueChanged<String> onSearchChanged;
  
 // المحاذاة الافتراضية للحقول تظل كما هي.
final TextAlign? textAlign;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: 200,
      child: TextFormFieldWidget(
        // نوسّط النص افتراضيًا لو الصفحة لم ترسل محاذاة.
        textAlign: textAlign ?? TextAlign.center,
        
        // يحدد خلفية الحقل وحدوده وأيقونة البحث.
        decoration: InputDecoration(
          hintText: 'ابحث عن ملاحظة',
         
          fillColor:const Color(0x66FFFFFF),
 
          filled: true,
          suffixIcon: Icon(Icons.search_outlined),

          // المسؤل عن الواجهه والشكل
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),

          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
          //مسؤل عن شكل الحقل اثناء الضغط
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: Color(0xFFEE9D05), width: 1.5),
          ),
        ),

        hintText: 'ابحث عن ملاحظة',
        maxLines: 1,
        onChanged: onSearchChanged,
      ),
    );
  }
}


