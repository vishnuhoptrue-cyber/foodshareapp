import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'login_page.dart';

void main() => runApp(const FoodShareApp());

class FoodShareApp extends StatelessWidget {
  const FoodShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FoodShare',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
      ),
      home: const WelcomePage(),
    );
  }
}

class AppColors {
  static const green = Color(0xFF168F4F);
  static const background = Color(0xFFF7F9F7);
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    // Move on to the next screen after the splash.
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (_, __, ___) => const LoginPage(),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 124,
                    height: 172,
                    child: CustomPaint(painter: FoodShareLogoPainter()),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'FoodShare',
                    style: TextStyle(
                      color: AppColors.green,
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the green location pin with a white fork inside.
/// If you have the logo as an SVG/PNG, replace the CustomPaint with
/// Image.asset('assets/logo.png') or flutter_svg's SvgPicture.asset(...).
class FoodShareLogoPainter extends CustomPainter {
  const FoodShareLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final green = Paint()..color = AppColors.green;
    final white = Paint()..color = AppColors.background;

    // ---- Pin (teardrop) ----
    final pin = Path()
      ..moveTo(w / 2, h)
      ..cubicTo(w * 0.22, h * 0.80, 0, h * 0.62, 0, w / 2)
      ..arcTo(Rect.fromLTWH(0, 0, w, w), math.pi, math.pi, false)
      ..cubicTo(w, h * 0.62, w * 0.78, h * 0.80, w / 2, h)
      ..close();
    canvas.drawPath(pin, green);

    // ---- Fork handle (cuts through the top of the pin) ----
    final cx = w / 2;
    final handleW = w * 0.085;
    canvas.drawRect(
      Rect.fromLTWH(cx - handleW / 2, 0, handleW, h * 0.40),
      white,
    );

    // ---- Fork head ----
    final headW = w * 0.34;
    final headTop = h * 0.26;
    final headBottom = h * 0.62;
    final head = RRect.fromRectAndCorners(
      Rect.fromLTRB(cx - headW / 2, headTop, cx + headW / 2, headBottom),
      topLeft: Radius.circular(headW * 0.45),
      topRight: Radius.circular(headW * 0.45),
      bottomLeft: Radius.circular(headW * 0.25),
      bottomRight: Radius.circular(headW * 0.25),
    );
    canvas.drawRRect(head, white);

    // ---- Tine gaps (green slots from the bottom up) ----
    final slotW = headW * 0.10;
    final slotTop = headTop + (headBottom - headTop) * 0.38;
    for (final dx in [-0.22, 0.0, 0.22]) {
      final x = cx + headW * dx;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - slotW / 2, slotTop, x + slotW / 2, headBottom + 1),
          Radius.circular(slotW / 2),
        ),
        green,
      );
    }

    // Clean outer tine edges so tines read as rounded ends.
    final tineW = headW * 0.17;
    for (final dx in [-0.39, -0.17, 0.17, 0.39]) {
      final x = cx + headW * dx;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
              x - tineW / 2, headBottom - tineW, x + tineW / 2, headBottom),
          Radius.circular(tineW / 2),
        ),
        white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}