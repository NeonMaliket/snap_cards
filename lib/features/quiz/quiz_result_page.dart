import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/features/quiz/model/quiz_report.dart';
import 'package:snap_cards/features/quiz/signals.dart';
import 'package:snap_cards/shared/shared.dart';

class QuizResultPage extends StatelessWidget {
  const QuizResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final report = quizReport.value.toList();
    return Padding(
      padding: .symmetric(horizontal: 20),
      child: CustomScrollView(
        slivers: [
          const SliverSpacer(height: 50),
          const SliverHeader(title: 'Quiz Result'),
          SliverList.separated(
            itemCount: report.length,
            itemBuilder: (BuildContext context, int index) {
              return HistoryItem(
                report: report[index],
              );
            },
            separatorBuilder: (BuildContext context, int index) =>
                SizedBox(
                  height: 20,
                ),
          ),
          const SliverSpacer(height: 20),
          const SliverMenuButton(),
          const SliverSpacer(height: 20),
          SliverToBoxAdapter(
            child: SnapButton(
              title: 'Re-take',
              height: 50,
              color: Colors.lightGreen,
              onClick: () {
                if (lastQuiz.value != null) {
                  Navigator.pushNamed(
                    context,
                    '/quiz/re_take',
                    arguments: lastQuiz.value,
                  );
                }
              },
            ),
          ),
          const SliverSpacer(height: 50),
        ],
      ),
    );
  }
}

class HistoryItem extends StatelessWidget {
  const HistoryItem({super.key, required this.report});

  final QuizReport report;

  @override
  Widget build(BuildContext context) {
    final isCorrect = report.isCorrect;
    final color = isCorrect ? Colors.green : Colors.red;
    return Container(
      padding: .all(20),
      decoration: decoration(color),
      child: Column(
        mainAxisAlignment: .start,
        spacing: 20,
        children: [
          Text(
            report.question.question,
            style: GoogleFonts.fredoka(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.yellow,
            ),
          ),
          Text(
            report.answer,
            style: GoogleFonts.fredoka(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
