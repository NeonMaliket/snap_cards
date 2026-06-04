import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/features/explorer/components/snap_button.dart';
import 'package:snap_cards/features/gemma/components/instalation_progress.dart';
import 'package:snap_cards/features/gemma/signals.dart';
import 'package:snap_cards/features/quiz/signals.dart';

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
                  SnapButton(
                    title: 'Photo',
                    onClick: () {
                      if (gemmaInstalled.value) {
                        pickImage(context);
                      }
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
                  if (historyLogs.value.isNotEmpty) {
                    Navigator.pushNamed(context, '/quiz_result');
                  }
                },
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
      await Navigator.pushNamed(context, '/quiz');
    }
  }

  Future<void> pickPdf(BuildContext context) async {
    final files = await pickFile(
      allowedExtensions: ['pdf'],
    );
    if (files != null && context.mounted) {
      selectedFiles.value = files;
      await Navigator.pushNamed(context, '/quiz');
    }
  }

  Future<List<PlatformFile>?> pickFile({
    List<String> allowedExtensions = const [],
    fileType = FileType.custom,
  }) async {
    final result = await FilePicker.pickFiles(
      allowMultiple: false,
      type: fileType,
      allowedExtensions: allowedExtensions,
      withData: true,
    );
    return result?.files;
  }
}
