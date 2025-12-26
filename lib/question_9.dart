import 'package:flutter/material.dart';
import 'question_screen.dart';

class Question9 extends StatelessWidget {
  const Question9({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return QuestionScreen(
      questionNumber: 9,
      totalQuestions: 9,
      questionText: 'الأفكار بأنك ستكون أفضل لو لم تكن موجودًا',
      imagePath: 'assets/images/q9.jpeg',
      onPrevious: () => Navigator.pop(context),
      isLast: true,

      /// عند الضغط على "عرض النتائج"
      onShowResults: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('سيتم عرض النتائج هنا')),
        );
      },
    );
  }
}
