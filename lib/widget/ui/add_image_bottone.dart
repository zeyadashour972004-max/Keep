import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddImageBottone extends StatelessWidget {
  const AddImageBottone({super.key, required this.AddImage});
  // دالة تستقبل مسار الصورة كنص وترسله لصفحة الإضافة.
  final void Function(String) AddImage;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'الصور',
      icon: Icon(Icons.image_outlined),
      // عملت متغير وخليتو async علشان ينتظر انتهاء العمليه
      onPressed: () async {
        // ImagePicker مسؤله عن  اختيار الصور من الهاتف
        final image = await ImagePicker().pickImage(
          // ImageSource مسؤله عن فتح المعرض
          source: ImageSource.gallery,
        );
        // إذا اختيرت صورة، يرسل مسارها للصفحة.
        if (image != null) AddImage(image.path);
      },
    );
  }
}
