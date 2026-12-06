import 'package:pdfrx/pdfrx.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Introspected()
class PdfDocumentContext {
  const PdfDocumentContext({required this.path});

  final String path;
}

@Component()
@Profile(['!test'])
class PdfEngine {
  @PostConstruct()
  Future<void> start() => pdfrxFlutterInitialize();
}

@Component()
@Log()
class PdfTools {
  PdfTools(
    this._mapper,
    @Value(r'${snap-cards.pdf.max-characters:4000}') this._limit,
  );

  final ObjectMapper _mapper;
  final int _limit;

  @Tool(description: 'The text of the PDF document the quiz is made from')
  Future<String> readDocument(ToolContext context) async {
    final document = _mapper.convertValue<PdfDocumentContext>(context.values);
    final pdf = await PdfDocument.openFile(document.path);
    try {
      final text = await _text(pdf);
      log.info(
        'Read ${pdf.pages.length} pages of «${document.path.split('/').last}»',
      );
      return text.length > _limit ? text.substring(0, _limit) : text;
    } finally {
      await pdf.dispose();
    }
  }

  Future<String> _text(PdfDocument pdf) async {
    final text = StringBuffer();
    for (final page in pdf.pages) {
      if (text.length >= _limit) {
        break;
      }
      text.writeln(await page.loadSearchText(ensureLoaded: true) ?? '');
    }
    return text.toString();
  }
}
