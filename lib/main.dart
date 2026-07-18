import 'package:bing_bong/home.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const String kCurrentTextFontFamily = 'Darumadrop One';
const String kPreviousTextFontFamily = 'Lexend';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF88B4DF);
    const surfaceColor = Color(0xFFF4F8FD);
    const accentColor = Color(0xFF1C5FA3);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bing Bong Oracle',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.light,
          seedColor: accentColor,
          primary: accentColor,
          surface: surfaceColor,
          secondary: const Color(0xFF4D92D9),
        ),
        scaffoldBackgroundColor: backgroundColor,
        textTheme: GoogleFonts.darumadropOneTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      home: const Home(),
    );
  }
}
