import 'package:flutter/widgets.dart';
import 'package:signals/signals_flutter.dart';
import 'package:snap_cards/features/quiz/components/quiz.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/service/quiz_service.dart';
import 'package:snap_cards/shared/components/loader.dart';
import 'package:snap_cards/src/bindings/bindings.dart';

class QuizPage extends SignalStatefulWidget {
  const QuizPage({
    super.key,
    required this.quizParams,
  });

  final QuizParams quizParams;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late final FutureSignal<QuizModel> quiz;
  late final EffectCleanup _effectCleanup;

  @override
  void initState() {
    super.initState();
    quiz = futureSignal(
      () => parseSharedQuiz(params: widget.quizParams),
    );
    _effectCleanup = effect(() {
      quiz.value.map(
        data: (QuizModel value) {
          StoreQuizSignal(quiz: value.toEntity()).sendSignalToRust();
        },
        error: () {},
        loading: () {},
      );
    });
  }

  @override
  void dispose() {
    _effectCleanup();
    quiz.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: quiz.value.map(
          data: (QuizModel? model) {
            if (model == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.pushReplacementNamed(context, '/error');
              });
              return SizedBox();
            }
            return Quiz(
              quizModel: model,
            );
          },
          error: (e, st) {
            debugPrint('Quiz generation failed: $e\n$st');
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacementNamed(context, '/error');
            });
            return SizedBox();
          },
          loading: () => const Loader(),
        ),
      ),
    );
  }
}
