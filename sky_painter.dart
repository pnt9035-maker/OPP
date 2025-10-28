import 'package:flutter/material.dart';
import 'dart:math';

class SkyPainter {
  void drawSky(Canvas canvas, Size size) {
    // 🌌 Vẽ nền trời gradient phủ TOÀN BỘ màn hình
    final Rect fullScreen = Rect.fromLTWH(0, 0, size.width, size.height);
    
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF001848), // xanh đậm ở trên
          Color(0xFF000010), // tím đen ở dưới
        ],
      ).createShader(fullScreen);

    // Vẽ nền phủ kín
    canvas.drawRect(fullScreen, bgPaint);

    drawStars(canvas, size);
    drawMoon(canvas, size);
    drawClouds(canvas, size);
  }

  void drawStars(Canvas canvas, Size size) {
    final starPaint = Paint()..color = Colors.white.withOpacity(0.85);
    final random = Random(42);
    
    // Tăng số sao và phân bố đều
    for (int i = 0; i < 150; i++) {
      double x = random.nextDouble() * size.width;
      double y = random.nextDouble() * size.height;
      double radius = random.nextDouble() * 1.5 + 0.5;
      canvas.drawCircle(Offset(x, y), radius, starPaint);
    }
  }

  void drawMoon(Canvas canvas, Size size) {
    // 🌕 Mặt trăng sáng
    final moonX = size.width * 0.85;
    final moonY = size.height * 0.15;
    
    final moonPaint = Paint()..color = const Color(0xFFFFF9C4);
    canvas.drawCircle(Offset(moonX, moonY), 45, moonPaint);

    // Vầng sáng quanh trăng
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF9C4).withOpacity(0.4),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(moonX, moonY), radius: 100));
    canvas.drawCircle(Offset(moonX, moonY), 100, glowPaint);
  }

  void drawClouds(Canvas canvas, Size size) {
    final cloudPaint = Paint()
      ..color = const Color.fromARGB(160, 200, 200, 230)
      ..style = PaintingStyle.fill;
    
    final random = Random(123);

    // Vẽ nhiều mây hơn và phân bố rộng hơn
    for (int i = 0; i < 8; i++) {
      double x = random.nextDouble() * (size.width + 100) - 50;
      double y = random.nextDouble() * size.height * 0.5;

      // Mây tròn nhiều lớp
      canvas.drawCircle(Offset(x, y), 28, cloudPaint);
      canvas.drawCircle(Offset(x + 25, y), 35, cloudPaint);
      canvas.drawCircle(Offset(x + 55, y), 30, cloudPaint);
      canvas.drawCircle(Offset(x + 20, y - 15), 25, cloudPaint);
    }
  }
}