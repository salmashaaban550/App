import 'package:flutter/material.dart';
import 'theme.dart';
import 'splash_screen.dart';

void main() => runApp(const FootballPredictorApp());

class FootballPredictorApp extends StatelessWidget {
  const FootballPredictorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Football Predictor',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: const SplashScreen(),
  );
}
