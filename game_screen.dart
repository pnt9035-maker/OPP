import 'package:flutter/material.dart';
import 'game_core/game_controller.dart';
import 'game_core/game_overlays.dart';
import 'game_core/game_buttons.dart';

class GameScreen extends StatefulWidget {
  // Widget chính chứa trạng thái và logic giao diện.
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  // Bộ điều khiển game, chứa logic cốt lõi.
  late GameController _controller;

  @override
  void initState() {
    super.initState();
    // Khởi tạo GameController và truyền TickerProvider (vsync) và hàm cập nhật UI.
    // onUpdate: () => setState(() {}) là cơ chế để GameController thông báo
    // cho Widget này tự vẽ lại sau mỗi tick game.
    _controller = GameController(vsync: this, onUpdate: () => setState(() {}));
  }

  @override
  void dispose() {
    // Giải phóng tài nguyên của GameController khi Widget bị hủy.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Cập nhật kích thước màn hình cho GameController xử lý vật lý và tạo platforms.
    _controller.updateScreenSize(MediaQuery.of(context).size);

    return Scaffold(
      body: Stack(
        // Stack cho phép chồng các lớp: Khung Game (Canvas) và các lớp phủ (Overlays).
        children: [
          // 1. Lớp Vẽ Khung Game (Canvas) - Nền game, player, platforms, obstacles.
          _controller.buildGameCanvas(onTap: () {
            // Xử lý sự kiện chạm: Nếu đang ở Menu, bắt đầu Game mới.
            if (_controller.isMenu) _controller.startNewGame(context);
          }),

          // 2. Lớp Hiển thị Điểm số (Overlay).
          buildScoreDisplay(_controller.score),

          // 3. Lớp Phủ Menu/Tạm dừng (Nếu đang ở trạng thái Menu).
          buildMenuOverlay(_controller),

          // 4. Lớp Phủ Game Over (Nếu đang ở trạng thái Game Over).
          buildGameOverOverlay(_controller),

          // 5. Cụm 2 nút điều khiển ảo cho thiết bị di động.
          GameButtonsOverlay(
            visible: _controller.isPlaying, // Chỉ hiển thị khi game đang chạy.
            onLeftDown: () => _controller.leftPressed = true, // Giữ nút trái
            onLeftUp: () => _controller.leftPressed = false,   // Nhả nút trái
            onRightDown: () => _controller.rightPressed = true, // Giữ nút phải
            onRightUp: () => _controller.rightPressed = false,   // Nhả nút phải
          ),
        ],
      ),
    );
  }
}