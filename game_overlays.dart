import 'package:flutter/material.dart';
import '../models/score.dart';
import 'game_controller.dart';
import '../leaderboard_screen.dart';

// Widget hiển thị điểm số hiện tại và điểm tốt nhất (ở góc trên).
Widget buildScoreDisplay(Score score) {
  return SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _shadowText("Score: ${score.current}"),
          _shadowText("Best: ${score.best}"),
        ],
      ),
    ),
  );
}

// Hàm tiện ích để tạo Text với hiệu ứng đổ bóng.
Widget _shadowText(String text) => Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        color: Colors.white,
        fontWeight: FontWeight.bold,
        shadows: [Shadow(blurRadius: 4, color: Colors.black, offset: Offset(2, 2))],
      ),
    );

// Widget hiển thị màn hình Menu (chưa chơi).
Widget buildMenuOverlay(GameController c) {
  // Ẩn nếu không phải trạng thái Menu.
  if (!c.isMenu) return const SizedBox.shrink();
  
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Tap to Start",
          // ... Style.
        ),
        const SizedBox(height: 30),
        // Nút chuyển đến Leaderboard.
        ElevatedButton.icon(
          onPressed: () {
            // Sử dụng contextRef từ GameController để điều hướng.
            if (c.contextRef != null) {
              Navigator.push(
                c.contextRef!,
                MaterialPageRoute(
                  builder: (context) => LeaderboardScreen(leaderboard: c.leaderboard),
                ),
              );
            }
          },
          icon: const Icon(Icons.emoji_events, size: 28),
          label: const Text('Leaderboard', style: TextStyle(fontSize: 20)),
          // ... Style.
        ),
      ],
    ),
  );
}

// Widget hiển thị màn hình Game Over.
Widget buildGameOverOverlay(GameController c) {
  // Ẩn nếu không phải trạng thái Game Over.
  if (!c.isGameOver) return const SizedBox.shrink();
  
  // Kiểm tra điểm số có phải là điểm cao mới không.
  final isTopScore = c.leaderboard.isTopScore(c.score.current);
  
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Game Over",
          // ... Style.
        ),
        const SizedBox(height: 20),
        
        // Hiển thị điểm cuối cùng.
        Text(
          "Score: ${c.score.current}",
          // ... Style.
        ),
        
        // Hiển thị huy hiệu New Top Score.
        if (isTopScore && c.score.current > 0)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              "🏆 New Top Score! 🏆",
              // ... Style.
            ),
          ),
        
        const SizedBox(height: 30),
        
        // Cụm nút Restart và Leaderboard.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Nút Restart: gọi hàm resetGame của GameController.
            ElevatedButton.icon(
              onPressed: () => c.resetGame(),
              icon: const Icon(Icons.refresh),
              label: const Text("Restart", style: TextStyle(fontSize: 18)),
              // ... Style.
            ),
            const SizedBox(width: 15),
            // Nút Leaderboard: điều hướng đến màn hình Leaderboard.
            ElevatedButton.icon(
              onPressed: () {
                if (c.contextRef != null) {
                  Navigator.push(
                    c.contextRef!,
                    MaterialPageRoute(
                      builder: (context) => LeaderboardScreen(leaderboard: c.leaderboard),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.emoji_events),
              label: const Text("Leaderboard", style: TextStyle(fontSize: 18)),
              // ... Style.
            ),
          ],
        ),
      ],
    ),
  );
}