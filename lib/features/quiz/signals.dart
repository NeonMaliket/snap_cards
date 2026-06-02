import 'package:file_picker/file_picker.dart';
import 'package:signals/signals.dart';

final selectedFiles = Signal<List<PlatformFile>>(
  [],
);
