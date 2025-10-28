import 'package:flutter/material.dart';
import 'game_screen.dart';
import 'package:flutter/services.dart';

void main() {
  // Đảm bảo Flutter framework đã được khởi tạo trước khi chạy ứng dụng.
  WidgetsFlutterBinding.ensureInitialized();
  
  // Tắt tất cả overlay warnings (Thường là các lỗi nhỏ không gây ảnh hưởng lớn đến game).
  FlutterError.onError = (FlutterErrorDetails details) {
    // Không làm gì - bỏ qua tất cả errors
  };
  
  runApp(SquidJumpApp());
}

class SquidJumpApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doodle Jump',
      // Ẩn biểu ngữ "Debug" ở góc trên bên phải.
      debugShowCheckedModeBanner: false,
      // Sử dụng theme tối (dark theme) cho toàn bộ ứng dụng.
      theme: ThemeData.dark(),
      // Đặt GameScreen là màn hình chính của ứng dụng.
      home: GameScreen(),
    );
  }
}