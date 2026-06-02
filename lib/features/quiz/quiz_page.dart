import 'package:flutter/widgets.dart';
import 'package:signals/signals_flutter.dart';
import 'package:snap_cards/features/gemma/gemma_service.dart';
import 'package:snap_cards/features/quiz/signals.dart';

final prompt = '''
    Create 10 quiz questions with 3 answers from this image.
    Response should be in json format:
    {
     "questions": [
        {
           "question": "__generated_question__",
           "answers": ["__answer_1__", "__answer_2__", "__answer_3__"]
        }
     ]
  }
    ''';

class QuizPage extends SignalStatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final quiz = futureSignal(() async {
    final selected = selectedFiles.value.first;
    final bytes = selected.bytes;
    if (bytes != null) {
      final answer = await GemmaService.instance.sendImage(
        imageBytes: bytes,
        message: prompt,
      );
      return answer;
    }
    return 'Bytes is null';
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: SafeArea(
        child: Center(
          child: quiz.value.map(
            data: (String? value) {
              return Text('Quiz for: $value');
            },
            error: () => Text('Model generation error...'),
            loading: () => Text('Loading..'),
          ),
        ),
      ),
    );
  }
}
