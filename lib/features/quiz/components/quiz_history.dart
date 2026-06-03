import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/features/quiz/components/signals.dart';
import 'package:snap_cards/features/quiz/model/history_log.dart';
import 'package:snap_cards/shared/shared.dart';

class QuizHistory extends StatelessWidget {
  const QuizHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final history = historyLogs.value.toList();
    return SafeArea(
      child: Padding(
        padding: .all(20),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                alignment: .center,
                padding: .all(10),
                child: Text(
                  "History",
                  style: GoogleFonts.playwriteAtGuides(
                    fontSize: 40,
                    fontWeight: .w500,
                  ),
                ),
              ),
            ),
            SliverList.separated(
              itemCount: history.length,
              itemBuilder: (BuildContext context, int index) {
                return HistoryItem(
                  item: history[index],
                );
              },
              separatorBuilder: (BuildContext context, int index) =>
                  SizedBox(
                    height: 20,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class HistoryItem extends StatelessWidget {
  const HistoryItem({super.key, required this.item});

  final HistoryLog item;

  @override
  Widget build(BuildContext context) {
    final isCorrect = item.isCorrect;
    final color = isCorrect ? Colors.green : Colors.red;
    return Container(
      padding: .all(20),
      decoration: decoration(color),
      child: Column(
        mainAxisAlignment: .start,
        spacing: 20,
        children: [
          Text(
            item.question.question,
            style: GoogleFonts.fredoka(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.yellow,
            ),
          ),
          Text(
            item.answer,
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
