import 'dart:async';

import 'dart:math' show min;
import 'dart:ui' as ui;

import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/ai/pdf_tools.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_usage.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

typedef QuizConversation = (A2uiConversation conversation, QuizUsage usage);

@Service()
@Log()
class QuizGenerator {
  QuizGenerator(
    ChatClientBuilder builder,
    this._catalog,
    this._pdfTools,
    this._mapper,
    @Value('resources:prompts/quiz-system.st') this._pdfInstructions,
    @Value('resources:prompts/quiz-user.st') this._pdfRequest,
    @Value('resources:prompts/quiz-image-system.st') this._imageInstructions,
    @Value('resources:prompts/quiz-image-user.st') this._imageRequest,
  ) : _chat = builder.build();

  static const _components = {'Quiz', 'QuizCard', 'QuizAnswer'};
  static const _maxPhotoSide = 1568;

  final ChatClient _chat;
  final A2uiCatalog _catalog;
  final PdfTools _pdfTools;
  final ObjectMapper _mapper;
  final Resource _pdfInstructions;
  final Resource _pdfRequest;
  final Resource _imageInstructions;
  final Resource _imageRequest;

  Future<QuizConversation> generate(String path, {bool image = false}) async {
    final usage = QuizUsage();
    final client = _chat.mutate().defaultAdvisors([usage]);
    if (!image) {
      client
        ..defaultTools([_pdfTools])
        ..defaultToolContext(
          _mapper.convertValue(PdfDocumentContext(path: path)),
        );
    }
    final conversation = A2uiConversation(
      client.build(),
      _catalog,
      instructions: await (image ? _imageInstructions : _pdfInstructions)
          .readAsString(),
      format: const ExpressFormatFactory(),
      components: _components,
    );
    _logProblems(conversation);
    final request = await (image ? _imageRequest : _pdfRequest).readAsString();
    unawaited(
      conversation.send(
        request,
        media: image ? await _photos(path) : const [],
      ),
    );
    return (conversation, usage);
  }

  static Future<List<Media>> _photos(String path) async {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        final scale = min(1.0, _maxPhotoSide / width);
        return ui.TargetImageSize(
          width: (width * scale).round(),
          height: (height * scale).round(),
        );
      },
    );
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    try {
      return [
        for (var top = 0; top < image.height; top += _maxPhotoSide)
          await _tile(image, top),
      ];
    } finally {
      image.dispose();
    }
  }

  static Future<Media> _tile(ui.Image image, int top) async {
    final width = image.width.toDouble();
    final height = min(_maxPhotoSide, image.height - top);
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImageRect(
      image,
      ui.Rect.fromLTWH(0, top.toDouble(), width, height.toDouble()),
      ui.Rect.fromLTWH(0, 0, width, height.toDouble()),
      ui.Paint(),
    );
    final tile = await recorder.endRecording().toImage(image.width, height);
    final png = await tile.toByteData(format: ui.ImageByteFormat.png);
    tile.dispose();
    return Media.bytes('image/png', png!.buffer.asUint8List());
  }

  void _logProblems(A2uiConversation conversation) {
    var seen = 0;
    conversation.addListener(() {
      for (final entry in conversation.entries.skip(seen)) {
        if (entry.kind
            case A2uiEntryKind.error ||
                A2uiEntryKind.sent ||
                A2uiEntryKind.failure) {
          log.warning('Quiz ${entry.kind.name}: ${entry.text}');
        }
      }
      seen = conversation.entries.length;
    });
  }
}
