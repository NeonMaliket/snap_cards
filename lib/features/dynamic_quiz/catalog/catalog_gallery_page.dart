import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:snap_cards/features/dynamic_quiz/catalog/quiz_answer_catalog_item.dart';
import 'package:snap_cards/features/dynamic_quiz/catalog/quiz_card_catalog_item.dart';
import 'package:snap_cards/features/dynamic_quiz/catalog/quiz_title_catalog_item.dart';
import 'package:snap_cards/features/dynamic_quiz/quiz_registry.dart';
import 'package:snap_cards/shared/shared.dart';

class CatalogGalleryPage extends StatefulWidget {
  const CatalogGalleryPage({super.key});

  @override
  State<CatalogGalleryPage> createState() =>
      _CatalogGalleryPageState();
}

class _CatalogGalleryPageState extends State<CatalogGalleryPage> {
  final DynamicQuizRegistry _registry = DynamicQuizRegistry();
  late final Catalog _catalog;

  @override
  void initState() {
    super.initState();
    _catalog = Catalog(
      [
        quizTitleCatalogItem(_registry),
        quizCardCatalogItem(_registry),
        quizAnswerCatalogItem(_registry),
      ],
      catalogId: 'com.snapcards.quiz',
    );
  }

  @override
  void dispose() {
    _registry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        spacing: 10,
        children: [
          Expanded(
            child: Theme(
              data: ThemeData(
                colorScheme: const ColorScheme.dark(
                  secondaryContainer: Colors.transparent,
                ),
                cardTheme: const CardThemeData(elevation: 0),
              ),
              child: DebugCatalogView(catalog: _catalog),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const SizedBox(
              width: double.infinity,
              child: MenuButton(),
            ),
          ),
        ],
      ),
    );
  }
}
