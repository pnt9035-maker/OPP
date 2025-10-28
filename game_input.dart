import 'package:flutter/services.dart';
import 'game_controller.dart';

// Hàm xử lý input từ bàn phím (được gọi bởi GameController).
void handleKeyboardInput(KeyEvent event, GameController c) {
  final key = event.logicalKey;
  
  // Xử lý khi nhấn phím (KeyDownEvent).
  if (event is KeyDownEvent) {
    // Phím 'A' hoặc Mũi tên trái.
    if (key == LogicalKeyboardKey.keyA || key == LogicalKeyboardKey.arrowLeft) {
      c.leftPressed = true;
    }
    // Phím 'D' hoặc Mũi tên phải.
    if (key == LogicalKeyboardKey.keyD || key == LogicalKeyboardKey.arrowRight) {
      c.rightPressed = true;
    }
  // Xử lý khi nhả phím (KeyUpEvent).
  } else if (event is KeyUpEvent) {
    // Phím 'A' hoặc Mũi tên trái.
    if (key == LogicalKeyboardKey.keyA || key == LogicalKeyboardKey.arrowLeft) {
      c.leftPressed = false;
    }
    // Phím 'D' hoặc Mũi tên phải.
    if (key == LogicalKeyboardKey.keyD || key == LogicalKeyboardKey.arrowRight) {
      c.rightPressed = false;
    }
  }
}