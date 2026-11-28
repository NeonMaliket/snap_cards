import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

Future<Uint8List> downscale(Uint8List imageBytes) {
  return FlutterImageCompress.compressWithList(
    imageBytes,
    minWidth: 1536,
    minHeight: 1536,
    quality: 85,
    format: CompressFormat.jpeg,
  );
}
