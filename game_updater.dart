import '../models/enums.dart';
import '../models/player.dart';
import 'game_controller.dart';

// Hàm cập nhật logic game chính, được gọi mỗi frame.
void updateGame(GameController c, double dt) {
  if (c.player == null || c.screenSize.width == 0) return;

  // --- 1. Xử lý Input và Di chuyển Player ---
  double moveSpeed = 200.0;
  if (c.leftPressed) {
    c.player!.vel.x = -moveSpeed; // Đặt vận tốc di chuyển trái
  } else if (c.rightPressed) {
    c.player!.vel.x = moveSpeed; // Đặt vận tốc di chuyển phải
  } else {
    c.player!.vel.x = 0; // Dừng di chuyển ngang
  }

  // --- 2. Giới hạn Player trong màn hình ---
  if (c.player!.pos.x < 0) {
    c.player!.pos.x = 0;
    c.player!.vel.x = 0;
  }
  if (c.player!.pos.x + c.player!.width > c.screenSize.width) {
    c.player!.pos.x = c.screenSize.width - c.player!.width;
    c.player!.vel.x = 0;
  }

  // --- 3. Cập nhật Vật lý Player ---
  c.player!.update(dt);

  // --- 4. Cập nhật Camera và Điểm số ---
  if (c.player!.pos.y < c.cameraY - 300) {
    c.cameraY = c.player!.pos.y + 300; // Camera đi theo Player
    
    // Logic tăng điểm số và kiểm tra phát âm thanh điểm.
    int oldScore = c.score.current;
    c.score.increase();
    int newScore = c.score.current;
    
    // Phát âm thanh điểm (chỉ phát khi điểm số tăng và đạt mốc 400).
    if (newScore > oldScore && newScore % 400 == 0) {
      c.soundManager.playScore();
    }
  }

  // --- 5. Cập nhật Môi trường ---
  c.platformManager.updateAll(dt, c.screenSize.width);
  c.platformManager.ensurePlatforms(c.screenSize.width, c.cameraY);
  
  // Đảm bảo luôn có chướng ngại vật mới xuất hiện.
  c.ensureObstacles();

  // Cập nhật obstacles
  for (var o in c.obstacles) {
    o.update(dt, c.screenSize.width);
  }

  // --- 6. Kiểm tra Va chạm ---
  _checkCollisions(c, dt);
  
  // --- 7. Dọn dẹp ---
  _cleanup(c);
}

void _checkCollisions(GameController c, double dt) {
  if (c.player == null) return;
  
  c.hasLandedThisFrame = false;

  // Va chạm với platform (chỉ kiểm tra khi Player đang rơi).
  if (c.player!.vel.y > 0) {
    for (var p in c.platformManager.platforms) {
      final plat = p.rect;
      
      // Kiểm tra vị trí Y (trên platform).
      bool isAbovePlatform = c.player!.pos.y + c.player!.height <= plat.top + 15;
      
      // Kiểm tra overlap theo trục X (ngang với platform).
      bool overlapX = c.player!.pos.x + c.player!.width > plat.left + 5 && 
                     c.player!.pos.x < plat.right - 5;

      if (isAbovePlatform && overlapX) {
        double nextY = c.player!.pos.y + c.player!.vel.y * dt;
        
        // Va chạm xảy ra trong frame này (vị trí tiếp theo vượt qua top của platform).
        if (nextY + c.player!.height >= plat.top) {
          // Đặt Player lên trên platform, dừng vận tốc rơi.
          c.player!.pos.y = plat.top - c.player!.height;
          c.player!.vel.y = 0;
          c.player!.jump(); // Thực hiện nhảy lên.

          // Phát âm thanh nhảy.
          c.soundManager.playJump();

          // Xử lý platform biến mất.
          if (p.type == PlatformType.disappearing) {
            p.willDisappear = true;
            // Phát âm thanh va chạm/platform bị đánh.
            c.soundManager.playObstacleHit();
          }
          
          c.hasLandedThisFrame = true;
          c.fallTime = 0.0;
          break; // Đã va chạm, thoát vòng lặp.
        }
      }
    }
  }

  // Đếm thời gian rơi (dùng cho debug hoặc logic sau này).
  if (!c.hasLandedThisFrame) {
    c.fallTime += dt;
  }

  // Va chạm với obstacles.
  final playerRect = c.player!.toRect();
  for (var o in c.obstacles) {
    final obstacleRect = o.toRect();
    // Nếu có sự giao nhau (overlap) giữa hai hình chữ nhật.
    if (playerRect.overlaps(obstacleRect)) {
      // Phát âm thanh va chạm.
      c.soundManager.playObstacleHit();
      _gameOver(c); // Kết thúc Game.
      return;
    }
  }

  // Kiểm tra rơi xuống vùng chết (Phần dưới cùng màn hình).
  // Tính vị trí thực của Player trên màn hình (đã trừ cameraY).
  final playerScreenY = c.player!.pos.y - (c.cameraY - c.screenSize.height);
  final deathZoneY = c.screenSize.height - 100;
  
  if (playerScreenY >= deathZoneY) {
    _gameOver(c);
    return;
  }
}

// Xử lý logic khi Game Over.
void _gameOver(GameController c) {
  c.status = GameStatus.gameOver;
  
  // Phát âm thanh game over.
  c.soundManager.playGameOver();
  
  // Dừng nhạc nền.
  c.soundManager.stopBackgroundMusic();
  
  // Cập nhật điểm cao nhất.
  if (c.score.current > c.score.best) {
    c.score.best = c.score.current;
  }
  
  // Lưu điểm vào Leaderboard.
  c.leaderboard.addScore(c.score.current);
}

// Dọn dẹp các đối tượng không cần thiết.
void _cleanup(GameController c) {
  // Loại bỏ các platform đã biến mất.
  c.platformManager.platforms.removeWhere((p) => p.isGone);
}