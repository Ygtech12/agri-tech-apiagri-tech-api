import 'package:flutter/material.dart';
import 'dart:math' as math;

class WeatherWaveGraph extends StatefulWidget {
  const WeatherWaveGraph({super.key});

  @override
  State<WeatherWaveGraph> createState() => _WeatherWaveGraphState();
}

class _WeatherWaveGraphState extends State<WeatherWaveGraph> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // ሞገዱ እንዲንቀሳቀስ የሚያደርግ መቆጣጠሪያ
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(); // ያለማቋረጥ እንዲደጋገም
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(double.infinity, 120),
          painter: WavePainter(_controller.value),
        );
      },
    );
  }
}

class WavePainter extends CustomPainter {
  final double animationValue;
  WavePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = const Color(0xFF4CAF50).withOpacity(0.3)
      ..style = PaintingStyle.fill;

    Path path = Path();
    path.moveTo(0, size.height);

    // ሞገዱን በ Sine wave ፎርሙላ መሳል
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        size.height / 2 + math.sin((i / size.width * 2 * math.pi) + (animationValue * 2 * math.pi)) * 15,
      );
    }

    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
    
    // ሁለተኛ ደብዘዝ ያለ ሞገድ ለበለጠ ውበት
    Paint paint2 = Paint()
      ..color = const Color(0xFF4CAF50).withOpacity(0.1)
      ..style = PaintingStyle.fill;

    Path path2 = Path();
    path2.moveTo(0, size.height);
    for (double i = 0; i <= size.width; i++) {
      path2.lineTo(
        i,
        size.height / 2 + math.cos((i / size.width * 2 * math.pi) + (animationValue * 2 * math.pi)) * 20,
      );
    }
    path2.lineTo(size.width, size.height);
    path2.close();
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}