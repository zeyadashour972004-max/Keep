import 'package:flutter/material.dart';

class NewIndexCard extends StatelessWidget {
  const NewIndexCard({super.key, required this.index, required this.onMove, required this.child});

  final int index; // يحتفظ برقم هذا الكارت.
  final void Function(int oldIndex, int newIndex) onMove; // تستقبل مكان الكارت القديم والجديد.
  final Widget child; //  ويدجت السحب.

  @override
  Widget build(BuildContext context) {
    return DragTarget<int>(
      onAcceptWithDetails: (details) {
        // تعمل بعد إفلات كارت فوق هذا الكارت.
        onMove(details.data, index); // ترسل رقم الكارت المسحوب ورقم مكان الإفلات.
      },
       // عملت كده علشان ابين اني مش محتاج تفاصيل اضافيه
      builder: (context, _, _) {
       
        
        return Draggable<int>(
          data: index, // الرقم الذي سيصل إلى DragTarget.

          child: child,
          feedback: Material(
            color: Colors.transparent, // يجعل خلفية النسخة شفافة.
            child: SizedBox(
              child: child,
              width: MediaQuery.of(context).size.width/ 2 - 10),
          ),

          childWhenDragging: Opacity(
            // يترك مكان الكارت الأصلي ظاهرًا بشكل باهت.
            opacity: 0.3, // يجعل الكارت الأصلي شفافًا جزئيًا وقت السحب.
            child: child, // يعرض الكارت في مكانه الأصلي.
          ),
        );
      },
    );
  }
}
