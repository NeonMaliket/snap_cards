import 'package:snap_cards/features/ai/installer.dart';
import 'package:snap_cards/features/ai/prompts.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/signals.dart';
import 'package:snap_cards/src/bindings/signals/signals.dart';

Future<String> generateQuizContent({
  required QuizParams params,
  required String systemPrompt,
}) async {
  switch (params) {
    case QuizParams(
      fileType: .img,
      file: final file,
    ):
      if (!aiService.supportsImages()) {
        throw Exception(
          'The selected model does not support image input',
        );
      }
      return aiService.sendImage(
        imageBytes: await file.readAsBytes(),
        systemPrompt: systemPrompt,
      );

    case QuizParams(
      fileType: .pdf,
      file: final file,
    ):
      final parsedFuture = PdfContentSignal.rustSignalStream.first;
      ParsePdfSignal(filePath: file.xFile.path).sendSignalToRust();
      final content = (await parsedFuture).message.content;
      return aiService.sendText(
        systemPrompt: systemPrompt,
        message: content.substring(0, content.length ~/ 2),
      );

    default:
      throw Exception('Missed fileType: ${params.fileType}');
  }
}

Future<QuizModel> parseSharedQuiz({
  required QuizParams params,
}) async {
  final jsonString = await generateQuizContent(
    params: params,
    systemPrompt: quizGenerationPrompt,
  );

  final quizModel = QuizModel.fromJsonString(jsonString);
  lastQuiz.value = quizModel;
  return quizModel;
}
