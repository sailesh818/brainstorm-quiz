import 'package:brain_storm_quiz/pages/home_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const WordQuizApp());
}

class WordQuizApp extends StatelessWidget {
  const WordQuizApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Word Quiz Puzzle',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}
