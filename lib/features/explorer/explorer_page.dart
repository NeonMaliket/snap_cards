import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:signals/signals_flutter.dart';
import 'package:snap_cards/features/ai/components/instalation_progress.dart';
import 'package:snap_cards/features/ai/installer.dart';
import 'package:snap_cards/features/ai/signals.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/signals.dart';
import 'package:snap_cards/shared/shared.dart';

class ExplorerPage extends StatelessWidget {
  const ExplorerPage({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisAlignment: .center,
        spacing: 20,
        children: [
          Spacer(),
          Text(
            'Upload content for splitting',
            style: GoogleFonts.playwriteAtGuides(
              fontSize: 20,
              fontWeight: .w500,
            ),
          ),
          Column(
            spacing: 5,
            children: [
              Row(
                spacing: 5,
                mainAxisAlignment: .center,
                children: [
                  SnapButton(
                    title: 'PDF',
                    color: Colors.red,
                    onClick: () {
                      if (gemmaInstalled.value) {
                        pickPdf(context);
                      }
                    },
                  ),
                  SignalBuilder(
                    builder: (_) {
                      final imagesSupported = activeAiService.value
                          .supportsImages();
                      return SnapButton(
                        title: 'Photo',
                        color: imagesSupported
                            ? Colors.green
                            : Colors.grey,
                        onClick: () {
                          if (gemmaInstalled.value &&
                              imagesSupported) {
                            pickImage(context);
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
              SnapButton(
                title: 'History',
                color: Colors.amber,
                width: 310,
                height: 75,
                onClick: () {
                  if (gemmaInstalled.value) {
                    Navigator.pushNamed(context, '/quiz/history');
                  }
                },
              ),
              if (kDebugMode)
                SnapButton(
                  title: 'Catalog',
                  color: Colors.purpleAccent,
                  width: 310,
                  height: 50,
                  onClick: () {
                    Navigator.pushNamed(context, '/catalog');
                  },
                ),
              SignalBuilder(
                builder: (_) {
                  return SnapSwitch(
                    title: 'Use Local Model',
                    color: Colors.blue,
                    value: useLocalAi.value,
                    onChanged: (useLocalModel) {
                      useLocalAi.value = useLocalModel;
                      if (useLocalModel) {
                        useGemma.value = false;
                      }
                      unawaited(install());
                    },
                  );
                },
              ),
              SignalBuilder(
                builder: (_) => SnapSwitch(
                  title: 'Use Gemma',
                  color: Colors.blue,
                  value: useGemma.value,
                  onChanged: (useGemmaModel) {
                    useGemma.value = useGemmaModel;
                    if (useGemmaModel) {
                      useLocalAi.value = false;
                    }
                    unawaited(install());
                  },
                ),
              ),
              SignalBuilder(
                builder: (_) => SnapSwitch(
                  title: 'Use Gen UI',
                  color: Colors.blue,
                  value: useGenAi.value,
                  onChanged: (useGenUi) {
                    useGenAi.value = useGenUi;
                    unawaited(install());
                  },
                ),
              ),
            ],
          ),
          Spacer(),
          InstalationProgress(),
        ],
      ),
    );
  }

  Future<void> pickImage(BuildContext context) async {
    final files = await pickFile(
      fileType: FileType.image,
    );
    if (files != null && context.mounted) {
      selectedFiles.value = files;
      await Navigator.pushNamed(
        context,
        '/quiz',
        arguments: QuizParams(
          file: files.first,
          fileType: .img,
        ),
      );
    }
  }

  Future<void> pickPdf(BuildContext context) async {
    final files = await pickFile(
      allowedExtensions: ['pdf'],
    );
    if (files != null && context.mounted) {
      await Navigator.pushNamed(
        context,
        '/quiz',
        arguments: QuizParams(
          file: files.first,
          fileType: .pdf,
        ),
      );
    }
  }

  Future<List<PlatformFile>?> pickFile({
    List<String> allowedExtensions = const [],
    fileType = FileType.custom,
  }) async {
    final files = await FilePicker.pickFile(
      type: fileType,
      allowedExtensions: allowedExtensions,
    );
    return files == null ? [] : [files];
  }
}
