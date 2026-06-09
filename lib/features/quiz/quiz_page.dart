import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:signals/signals_flutter.dart';
import 'package:snap_cards/features/gemma/gemma_service.dart';
import 'package:snap_cards/features/gemma/prompts.dart';
import 'package:snap_cards/features/quiz/components/quiz.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/signals.dart';
import 'package:snap_cards/shared/components/loader.dart';
import 'package:snap_cards/src/bindings/bindings.dart';

enum QuizFileType { pdf, img }

class QuizParams {
  final PlatformFile file;
  final QuizFileType fileType;

  QuizParams({required this.file, required this.fileType});
}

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
    quiz = futureSignal(parseSharedQuiz);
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
                Navigator.pushNamed(context, '/error');
              });
              return SizedBox();
            }
            return Quiz(
              quizModel: model,
            );
          },
          error: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushNamed(context, '/error');
            });
            return SizedBox();
          },
          loading: () => const Loader(),
        ),
      ),
    );
  }

  Future<QuizModel> parseSharedQuiz() async {
    final params = widget.quizParams;
    final String jsonString;

    switch (params) {
      case QuizParams(
            fileType: .img,
            file: final file,
          )
          when file.bytes != null:
        jsonString = await GemmaService.instance.sendImage(
          imageBytes: file.bytes!,
          systemPrompt: quizGenerationPrompt,
        );

      case QuizParams(
            fileType: .pdf,
            file: final file,
          )
          when file.bytes != null:
        final parsedFuture = PdfContentSignal.rustSignalStream.first;
        ParsePdfSignal(filePath: file.xFile.path).sendSignalToRust();
        jsonString = await GemmaService.instance.sendText(
          systemPrompt: quizGenerationPrompt,
          message: (await parsedFuture).message.content,
        );

      default:
        throw Exception('Bytes is null');
    }

    final quizModel = QuizModel.fromJsonString(jsonString);
    lastQuiz.value = quizModel;
    return quizModel;
  }
}
