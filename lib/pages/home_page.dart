import 'dart:math';
import 'package:brain_storm_quiz/pages/quiz_page.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> scaleAnim;
  late final Animation<double> fadeAnim;
  final Random random = Random();

  // Particle positions
  final List<Offset> particlePositions = List.generate(
      50, (_) => Offset(Random().nextDouble(), Random().nextDouble()));

  // Floating cubes/triangles
  final List<Offset> cubePositions = List.generate(
      10, (_) => Offset(Random().nextDouble(), Random().nextDouble()));

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    scaleAnim = Tween(begin: 0.9, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    fadeAnim = Tween(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Neon floating orb widget
  Widget neonOrb(double size, Color color) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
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
                  color: color.withOpacity(0.35),
                  blurRadius: 120,
                  spreadRadius: 60,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Animated particle layer
  Widget particleLayer() {
    return Stack(
      children: particlePositions.map((pos) {
        final dx = pos.dx * MediaQuery.of(context).size.width;
        final dy = pos.dy * MediaQuery.of(context).size.height;
        final size = random.nextDouble() * 6 + 2;
        final color =
            Colors.primaries[random.nextInt(Colors.primaries.length)]
                .withOpacity(0.4);
        return Positioned(
          left: dx,
          top: dy,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color, blurRadius: 6, spreadRadius: 1)
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // Floating cube/triangle layer
  Widget cubeLayer() {
    return Stack(
      children: cubePositions.map((pos) {
        final dx = pos.dx * MediaQuery.of(context).size.width;
        final dy = pos.dy * MediaQuery.of(context).size.height;
        final size = random.nextDouble() * 30 + 20;
        final color =
            Colors.primaries[random.nextInt(Colors.primaries.length)]
                .withOpacity(0.3);
        return Positioned(
          left: dx,
          top: dy,
          child: Transform.rotate(
            angle: random.nextDouble() * pi,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(color: color, blurRadius: 12, spreadRadius: 2)
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Multi-layer animated wave background
  Widget animatedBackground() {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 2 * pi),
      duration: const Duration(seconds: 12),
      builder: (context, double angle, child) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: MultiWavePainter(angle),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Animated gradient waves
          animatedBackground(),

          // Neon orbs
          neonOrb(180, Colors.pinkAccent),
          neonOrb(200, Colors.blueAccent),
          neonOrb(150, Colors.purpleAccent),
          neonOrb(220, Colors.orangeAccent),

          // Particles
          particleLayer(),

          // Floating cubes
          cubeLayer(),

          // Center content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: scaleAnim,
                  child: FadeTransition(
                    opacity: fadeAnim,
                    child: const Text(
                      "Word Quiz Puzzle",
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                        shadows: [
                          Shadow(color: Colors.black87, blurRadius: 20)
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FadeTransition(
                  opacity: fadeAnim,
                  child: const Text(
                    "Train your brain • Learn new words • Play smarter",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizPage()),
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      gradient: const LinearGradient(
                        colors: [Color(0xfffc5c7d), Color(0xff6a82fb)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.white24,
                          blurRadius: 25,
                          spreadRadius: 2,
                          offset: Offset(0, 6),
                        )
                      ],
                    ),
                    child: const Text(
                      "START QUIZ",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                const Text(
                  "Play • Learn • Win",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white60,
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

// Multi-layer gradient wave painter
class MultiWavePainter extends CustomPainter {
  final double angle;
  MultiWavePainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Layer 1
    var path = Path();
    path.moveTo(0, size.height * 0.5 + sin(angle) * 20);
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        size.height * 0.5 + sin((i / size.width * 2 * pi) + angle) * 40,
      );
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    paint.shader = const LinearGradient(
      colors: [Color(0xff4facfe), Color(0xff00f2fe)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, paint);

    // Layer 2
    path = Path();
    path.moveTo(0, size.height * 0.6 + cos(angle) * 30);
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        size.height * 0.6 + cos((i / size.width * 2 * pi) + angle) * 50,
      );
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    paint.shader = const LinearGradient(
      colors: [Color(0xfffc67fa), Color(0xfffda085)],
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant MultiWavePainter oldDelegate) => true;
}
