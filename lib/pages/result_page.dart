import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class ResultPage extends StatefulWidget {
  final int score;
  final int total;

  const ResultPage({Key? key, required this.score, this.total = 10}) : super(key: key);

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _circleController;
  late String message;

  @override
  void initState() {
    super.initState();

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    // Determine message based on score
    double percent = widget.score / widget.total;
    if (percent >= 0.8) {
      message = "Amazing! 🎉";
      _confettiController.play();
    } else if (percent >= 0.5) {
      message = "Good Job! 👍";
      _confettiController.play();
    } else {
      message = "Keep Trying! 💪";
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _circleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double percent = widget.score / widget.total;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Quiz Result'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xfffc5c7d), Color(0xff6a82fb)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [Colors.green, Colors.blue, Colors.orange, Colors.pink, Colors.purple],
              numberOfParticles: 50,
              gravity: 0.3,
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Score Circle
                AnimatedBuilder(
                  animation: _circleController,
                  builder: (context, child) {
                    return SizedBox(
                      width: 180,
                      height: 180,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: _circleController.value * percent,
                            strokeWidth: 15,
                            backgroundColor: Colors.white24,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.yellowAccent),
                          ),
                          Center(
                            child: Text(
                              "${(percent * 100 * _circleController.value).ceil()}%",
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(color: Colors.black38, blurRadius: 6),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Dynamic message
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                  ),
                ),

                const SizedBox(height: 15),

                // Score text
                Text(
                  "You Scored ${widget.score} / ${widget.total}",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 40),

                // Back to Home Button
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xfffc5c7d), Color(0xff6a82fb)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Text(
                      "Back to Home",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
