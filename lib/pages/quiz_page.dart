import 'dart:math';
import 'dart:ui';
import 'package:brain_storm_quiz/models/riddle_model.dart';
import 'package:brain_storm_quiz/services/riddle_service.dart';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'result_page.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({Key? key}) : super(key: key);

  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> with TickerProviderStateMixin {
  List<Riddle> riddles = [];
  int currentIndex = 0;
  int score = 0;
  bool isAnswered = false;
  late ConfettiController _confettiController;
  final Random random = Random();

  late AnimationController _waveController;
  late AnimationController _timerController;

  static const int questionDuration = 10; // seconds

  @override
  void initState() {
    super.initState();
    _loadRiddles();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));

    _waveController =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat();

    _timerController =
        AnimationController(vsync: this, duration: const Duration(seconds: questionDuration))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && !isAnswered) {
              nextQuestion();
            }
          })
          ..forward();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _waveController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  Future<void> _loadRiddles() async {
    riddles = await RiddleService().loadRiddles();
    setState(() {});
  }

  void checkAnswer(String selected) {
    if (isAnswered) return;

    setState(() {
      if (selected == riddles[currentIndex].answer) {
        score++;
        _confettiController.play();
      }
      isAnswered = true;
      _timerController.stop();
    });

    Future.delayed(const Duration(seconds: 1), () {
      nextQuestion();
    });
  }

  void nextQuestion() {
    if (currentIndex < riddles.length - 1) {
      setState(() {
        currentIndex++;
        isAnswered = false;
        _timerController.reset();
        _timerController.forward();
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ResultPage(score: score)),
      );
    }
  }

  Widget neonOrb(double size, Color color) {
    final dx = random.nextDouble() * MediaQuery.of(context).size.width;
    final dy = random.nextDouble() * MediaQuery.of(context).size.height;
    return Positioned(
      left: dx,
      top: dy,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 100,
              spreadRadius: 50,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (riddles.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    Riddle currentRiddle = riddles[currentIndex];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Word Quiz Puzzle"),
      ),
      body: Stack(
        children: [
          // Animated gradient waves background
          AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              return CustomPaint(
                size: MediaQuery.of(context).size,
                painter: WavePainter(_waveController.value * 2 * pi),
              );
            },
          ),

          // Neon orbs
          neonOrb(120, Colors.pinkAccent),
          neonOrb(160, Colors.blueAccent),
          neonOrb(140, Colors.purpleAccent),
          neonOrb(180, Colors.orangeAccent),

          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Score bar
                  LinearProgressIndicator(
                    value: (currentIndex + 1) / riddles.length,
                    backgroundColor: Colors.white24,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.yellowAccent),
                  ),
                  const SizedBox(height: 20),

                  // Timer circular progress
                  AnimatedBuilder(
                    animation: _timerController,
                    builder: (context, child) {
                      return SizedBox(
                        width: 60,
                        height: 60,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: 1 - _timerController.value,
                              color: Colors.orangeAccent,
                              backgroundColor: Colors.white24,
                              strokeWidth: 6,
                            ),
                            Center(
                              child: Text(
                                "${(questionDuration * (1 - _timerController.value)).ceil()}",
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Glassmorphic question card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          currentRiddle.question,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Answer options
                  ...currentRiddle.options.map((option) {
                    final bool isCorrect = option == currentRiddle.answer;
                    Color buttonColor = Colors.white.withOpacity(0.9);
                    if (isAnswered) {
                      buttonColor = isCorrect
                          ? Colors.greenAccent.shade400
                          : Colors.redAccent.shade400;
                    }
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          padding: const EdgeInsets.symmetric(
                              vertical: 15, horizontal: 20),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        onPressed: isAnswered ? null : () => checkAnswer(option),
                        child: Text(
                          option,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),

          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.orange,
                Colors.pink,
                Colors.purple
              ],
              numberOfParticles: 40,
              gravity: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom painter for gradient waves
class WavePainter extends CustomPainter {
  final double angle;
  WavePainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height * 0.5);
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        size.height * 0.5 +
            sin((i / size.width * 2 * pi) + angle) * 40,
      );
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    paint.shader = const LinearGradient(
      colors: [Color(0xffff9966), Color(0xffff5e62), Color(0xff00c3ff)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) => true;
}
