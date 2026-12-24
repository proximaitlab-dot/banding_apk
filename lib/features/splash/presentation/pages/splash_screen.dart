import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/student_route_list.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/theme/colors.dart';
import '../../../auth/domain/repositories/auth_repository.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 5), _go);
  }

  Future<void> _go() async {
    if (!mounted) return;
    try {
      final loggedIn = await di.sl<AuthRepository>().isLoggedIn();
      if (loggedIn) {
        final user = await di.sl<AuthRepository>().getCurrentUser();
        if (!mounted) return;
        if (user?.role == 'student') {
          context.go(StudentRouteList.dashboard.route);
          return;
        }
      }
    } catch (_) {}
    if (mounted) context.go('/login');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.primaryDeep,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.secondary,
                AppColors.primary,
                AppColors.primaryDeep,
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // ─── ছাত্রদের ছবি — একদম নিচে ───
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: SizedBox(
                    height: 230,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/splash_students.png',
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.bottomCenter,
                      errorBuilder: (_, __, ___) => CustomPaint(
                        painter: _StudentsPainter(),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 4),
                    Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(30),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.25)),
                      ),
                      child: const Icon(Icons.school_rounded,
                          color: Colors.white, size: 62),
                    ),
                    const SizedBox(height: 24),
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: 'Coaching',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          TextSpan(
                            text: 'Sheba',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: AppColors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 54,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'স্মার্ট কোচিং এর স্মার্ট সমাধান',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withOpacity(0.92),
                      ),
                    ),
                    const SizedBox(height: 26),
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                    const Spacer(flex: 5),
                    Text(
                      'A Product of',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Proxima IT Lab',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ছাত্রদের সিলুয়েট + হালকা শহরের স্কাইলাইন (fallback আর্ট)।
class _StudentsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // হালকা শহরের স্কাইলাইন
    final sky = Paint()..color = Colors.white.withOpacity(0.08);
    final baseY = h;
    final buildings = [
      [0.04, 0.45], [0.12, 0.62], [0.20, 0.38], [0.28, 0.55],
      [0.62, 0.5], [0.72, 0.68], [0.82, 0.42], [0.90, 0.58],
    ];
    for (final b in buildings) {
      final bx = w * b[0];
      final bh = h * b[1];
      final bw = w * 0.07;
      canvas.drawRect(Rect.fromLTWH(bx, baseY - bh, bw, bh), sky);
    }

    // মাটির রেখা
    final ground = Paint()..color = Colors.white.withOpacity(0.10);
    canvas.drawRect(Rect.fromLTWH(0, h - 6, w, 6), ground);

    // দুই ছাত্র (পেছন থেকে — ব্যাকপ্যাক দেখা যায়)
    _student(canvas, Offset(w * 0.42, h), h * 0.62, Colors.white.withOpacity(0.92), raiseArm: false);
    _student(canvas, Offset(w * 0.58, h), h * 0.70, Colors.white.withOpacity(0.92), raiseArm: true);
  }

  void _student(Canvas canvas, Offset feet, double bodyH, Color color,
      {bool raiseArm = false}) {
    final paint = Paint()..color = color;
    final headR = bodyH * 0.16;
    final shoulderY = feet.dy - bodyH + headR * 2;

    // মাথা
    canvas.drawCircle(Offset(feet.dx, feet.dy - bodyH + headR), headR, paint);

    // শরীর (কাঁধ থেকে পা পর্যন্ত trapezoid)
    final bodyW = bodyH * 0.34;
    final body = Path()
      ..moveTo(feet.dx - bodyW / 2, shoulderY)
      ..lineTo(feet.dx + bodyW / 2, shoulderY)
      ..lineTo(feet.dx + bodyW * 0.42, feet.dy)
      ..lineTo(feet.dx - bodyW * 0.42, feet.dy)
      ..close();
    canvas.drawPath(body, paint);

    // ব্যাকপ্যাক (একটু পাশে, গাঢ়)
    final bagPaint = Paint()..color = color.withOpacity(0.55);
    final bagW = bodyW * 0.5;
    final bagH = bodyH * 0.42;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(feet.dx + bodyW * 0.18, shoulderY + headR * 0.3, bagW, bagH),
        Radius.circular(bagW * 0.3),
      ),
      bagPaint,
    );

    // উঁচু করা হাত
    if (raiseArm) {
      final arm = Paint()
        ..color = color
        ..strokeWidth = bodyH * 0.07
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(feet.dx - bodyW * 0.35, shoulderY + bodyH * 0.1),
        Offset(feet.dx - bodyW * 0.7, shoulderY - bodyH * 0.18),
        arm,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
