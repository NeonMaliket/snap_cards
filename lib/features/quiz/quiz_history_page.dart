import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/shared/shared.dart';

class QuizHistoryPage extends StatelessWidget {
  const QuizHistoryPage({super.key, required this.history});

  final List<QuizModel> history;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          const SliverHeader(title: 'History'),
          SliverList.separated(
            itemCount: history.length,
            itemBuilder: (BuildContext context, int index) {
              final quiz = history[index];
              return SnapButton(
                height: 50,
                title: quiz.title,
                color: Colors.grey,
                textStyle: GoogleFonts.fredoka(
                  fontSize: 18,
                  fontWeight: FontWeight.w200,
                  color: Colors.white,
                ),
                onClick: () {
                  Navigator.pushNamed(
                    context,
                    '/quiz/re_take',
                    arguments: quiz,
                  );
                },
              );
            },
            separatorBuilder: (BuildContext context, int index) =>
                SizedBox(height: 20),
          ),
          SliverSpacer(height: 50),
          SliverMenuButton(),
        ],
      ),
    );
  }
}
