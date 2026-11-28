import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:snap_cards/features/dynamic_quiz/catalog/schema.dart';
import 'package:snap_cards/features/dynamic_quiz/quiz_registry.dart';
import 'package:snap_cards/features/quiz/components/quiz.dart';

CatalogItem quizTitleCatalogItem(DynamicQuizRegistry registry) => CatalogItem(
  name: 'QuizTitle',
  dataSchema: quizTitleSchema,
  widgetBuilder: (itemContext) {
    final data = itemContext.data as JsonMap;
    final title = data['title'] as String? ?? '';
    registry.title = title;

    return Center(
      child: QuizTitle(title: title),
    );
  },
  exampleData: [
    () => '''
      [
        {
          "id": "root",
          "component": "QuizTitle",
          "title": "Signals in Flutter"
        }
      ]
    ''',
  ],
);
