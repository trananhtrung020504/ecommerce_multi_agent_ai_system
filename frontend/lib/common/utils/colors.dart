import 'package:flutter/material.dart';


final pinkColor = const Color(0xFFFF6BCB);
final pinkDark = const Color(0xFFE8388B);


const brandGradient = LinearGradient(
  colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const brandGradientVertical = LinearGradient(
  colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

const blueGradient = LinearGradient(
  colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const successGradient = LinearGradient(
  colors: [Color(0xFF10B981), Color(0xFF34D399)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);


final orange1 = Colors.deepOrange;
final orange2 = Colors.deepOrangeAccent;
final pink1 = Colors.pinkAccent;
final blue1 = Colors.blue;
final blueCore = Colors.indigo;
final darkBlue = Colors.blue.shade900;
final lightBlue = Colors.blue.shade400;
final darkGrey = Colors.grey.shade600;
final black = Colors.black;
final coreColor = [blueCore, blueCore];
final whiteBackground = const Color(0xFFF8F9FC);


List<BoxShadow> cardShadowLight = [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  ),
];

List<BoxShadow> cardShadowDark = [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.3),
    blurRadius: 12,
    offset: const Offset(0, 4),
  ),
];