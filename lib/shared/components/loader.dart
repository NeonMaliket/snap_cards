import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Loader extends StatelessWidget {
  const Loader({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: .center,
      child: Text(
        'Loading...',
        style: GoogleFonts.playwriteAtGuides(
          fontSize: 20,
          fontWeight: .w500,
        ),
      ),
    );
  }
}
