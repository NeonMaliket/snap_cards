import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/shared/shared.dart';

class ErrorPage extends StatelessWidget {
  const ErrorPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      crossAxisAlignment: .center,
      spacing: 25,
      children: [
        Text(
          'Something went wrong',
          style: GoogleFonts.playwriteAtGuides(
            fontSize: 20,
            color: Colors.amber,
          ),
        ),
        const MenuButton(),
      ],
    );
  }
}
