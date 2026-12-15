import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

final class QuizUsage implements StreamAdvisor {
  final Stopwatch _watch = Stopwatch();
  QuizStats? stats;

  @override
  String get name => 'QuizUsage';

  @override
  int get order => 0;

  @override
  Stream<ChatClientResponse> adviseStream(
    ChatClientRequest request,
    StreamAdvisorChain chain,
  ) async* {
    _watch.start();
    ChatResponse? last;
    await for (final response in chain.nextStream(request)) {
      last = response.chatResponse ?? last;
      yield response;
    }
    _watch.stop();
    final metadata = last?.metadata;
    final turn = QuizStats(
      model: metadata?.model ?? 'unknown',
      duration: _watch.elapsed,
      inputTokens: metadata?.usage.promptTokens ?? 0,
      answerTokens: metadata?.usage.completionTokens ?? 0,
      cachedTokens: metadata?.usage.cacheReadInputTokens ?? 0,
    );
    stats = switch (stats) {
      final total? => QuizStats(
        model: turn.model,
        duration: turn.duration,
        inputTokens: total.inputTokens + turn.inputTokens,
        answerTokens: total.answerTokens + turn.answerTokens,
        cachedTokens: total.cachedTokens + turn.cachedTokens,
      ),
      null => turn,
    };
  }
}
