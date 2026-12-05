import 'package:flutter/material.dart';

import 'models.dart';

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF8A8D96),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

Color shiftColor(Shift s) => Color(s.color);

class ShiftDot extends StatelessWidget {
  final Shift shift;
  final double size;
  const ShiftDot(this.shift, {super.key, this.size = 10});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: shiftColor(shift),
        borderRadius: BorderRadius.circular(size / 2),
      ),
    );
  }
}
