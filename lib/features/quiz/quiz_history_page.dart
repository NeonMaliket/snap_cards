import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:signals/signals_hooks.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/signals.dart';
import 'package:snap_cards/shared/shared.dart';

class QuizHistoryPage extends SignalStatefulWidget {
  const QuizHistoryPage({super.key});

  @override
  State<QuizHistoryPage> createState() => _QuizHistoryPageState();
}

class _QuizHistoryPageState extends State<QuizHistoryPage> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          const SliverHeader(title: 'History'),
          quizHistory.value.map(
            data: (List<QuizModel> history) => SliverList.separated(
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
                  const SizedBox(height: 20),
            ),
            error: () =>
                const SliverToBoxAdapter(child: SizedBox.shrink()),
            loading: () =>
                const SliverToBoxAdapter(child: SizedBox.shrink()),
          ),
          SliverSpacer(height: 50),
          SliverMenuButton(),
        ],
      ),
    );
  }
}
