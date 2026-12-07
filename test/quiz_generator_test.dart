import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:snap_cards/src/features/ai/model_choice.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_generator.dart';
import 'package:spring_boot_starter_ai/testing.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';
import 'package:spring_boot_starter_test/spring_boot_starter_test.dart';

import 'spring_gen/quiz_generator.test.spring.dart';

String card(String country, String capital) =>
    'QuizCard("What is the capital of $country?", ['
    'QuizAnswer("$capital", true, Event("PickAnswer")), '
    'QuizAnswer("Berlin", false, Event("PickAnswer")), '
    'QuizAnswer("Vienna", false, Event("PickAnswer"))])';

Future<Uint8List> png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawPaint(ui.Paint());
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<(int, int)> sizeOf(Uint8List bytes) async {
  final frame = await (await ui.instantiateImageCodec(bytes)).getNextFrame();
  return (frame.image.width, frame.image.height);
}

final expressReply =
    '<a2ui>\n'
    'surface("quiz")\n'
    'root = Quiz("World capitals", ['
    '${card('France', 'Paris')}, ${card('Spain', 'Madrid')}, '
    '${card('Italy', 'Rome')}])\n'
    '</a2ui>';

@SpringBootTest()
@ActiveProfiles(['test'])
class QuizGeneratorTest {
  @TestBean(type: ChatModel)
  final model = MockChatModel();

  @Autowired()
  late QuizGenerator generator;

  @Autowired()
  late ModelChoice choice;

  @BeforeEach()
  void reset() => model.reset();

  @Test('the model writes the quiz in Express and it becomes a surface')
  Future<void> generates() async {
    model.respondStream([
      expressReply,
    ], usage: const Usage(promptTokens: 1500, completionTokens: 300));

    final (conversation, usage) = await generator.generate('a.pdf');
    while (conversation.busy) {
      await Future<void>.delayed(Duration.zero);
    }
    addTearDown(conversation.dispose);

    final surface = conversation.entries
        .where((entry) => entry.kind == A2uiEntryKind.surface)
        .single
        .surface!;
    expect(surface.componentsModel.get('root')?.type, 'Quiz');
    expect(usage.stats?.inputTokens, 1500);
    expect(usage.stats?.answerTokens, 300);
    final prompt = model.lastPrompt;
    expect(prompt.systemMessage?.text, contains('3-question'));
    expect(prompt.options?.toolContext, {'path': 'a.pdf'});
  }

  @Test(
    'a long photo goes to the model in readable pieces, without the PDF tool',
  )
  Future<void> generatesFromPhoto() async {
    choice.select(choice.models.last);
    model.respondStream([expressReply]);
    final photo = File('${Directory.systemTemp.path}/quiz-photo.png')
      ..writeAsBytesSync(await png(1000, 4000));

    final (conversation, _) = await generator.generate(photo.path, image: true);
    while (conversation.busy) {
      await Future<void>.delayed(Duration.zero);
    }
    addTearDown(conversation.dispose);

    final prompt = model.lastPrompt;
    final media = prompt.userMessage!.media;
    expect(media, hasLength(3));
    expect(media.map((m) => m.mimeType), everyElement('image/png'));
    expect(await sizeOf(media.last.bytes!), (1000, 864));
    expect(prompt.options?.toolContext, isEmpty);
    expect(prompt.systemMessage?.text, contains('about the image'));
  }

  @Test('a model of a small context gets one readable piece at random')
  Future<void> shrinksForSmallModels() async {
    choice.select(choice.models.first);
    model.respondStream([expressReply]);
    final photo = File('${Directory.systemTemp.path}/quiz-small.png')
      ..writeAsBytesSync(await png(1000, 4000));

    final (conversation, _) = await generator.generate(photo.path, image: true);
    while (conversation.busy) {
      await Future<void>.delayed(Duration.zero);
    }
    addTearDown(conversation.dispose);

    final media = model.lastPrompt.userMessage!.media;
    expect(media, hasLength(1));
    final (width, height) = await sizeOf(media.single.bytes!);
    expect(width, 1000);
    expect(height, lessThanOrEqualTo(768));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  runSpringTests();
}
