import 'package:flutter/material.dart';

// Өнгөнүүд
const Color cBg = Color(0xFF0E1014);
const Color cPanel = Color(0xFF171A21);
const Color cPanel2 = Color(0xFF1F232C);
const Color cLine = Color(0xFF2A2F3A);
const Color cText = Color(0xFFEEF1F6);
const Color cMute = Color(0xFF8B93A3);
const Color cHome = Color(0xFFFF7A45);
const Color cAway = Color(0xFF4AA3FF);
const Color cOk = Color(0xFF3CCF8E);
const Color cWarn = Color(0xFFFFCC33);
const Color cBad = Color(0xFFFF4D5E);
const Color cYellowCard = Color(0xFFE6B800);

// Текстийн загварууд
const TextStyle tsMute12 = TextStyle(color: cMute, fontSize: 12);
const TextStyle tsMute13 = TextStyle(color: cMute, fontSize: 13);
const TextStyle tsBold16 = TextStyle(fontSize: 16, fontWeight: FontWeight.w800);

/// 0 = гэрийн баг (улбар шар), 1 = зочин баг (цэнхэр)
Color teamColor(int i) => i == 0 ? cHome : cAway;

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: cBg,
    colorScheme: const ColorScheme.dark(
      primary: cHome,
      secondary: cAway,
      surface: cPanel,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: cBg,
      elevation: 0,
      centerTitle: false,
    ),
  );
}
