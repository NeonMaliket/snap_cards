import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

class SliverHeader extends StatelessWidget {
  const SliverHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        alignment: .center,
        padding: .all(10),
        child: Text(
          title,
          style: GoogleFonts.playwriteAtGuides(
            fontSize: 40,
            fontWeight: .w500,
          ),
        ),
      ),
    );
  }
}
