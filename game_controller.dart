import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/enums.dart';
import '../models/player.dart';
import '../models/platform_manager.dart';
import '../models/score.dart';
import '../models/obstacle.dart';
import '../models/vector2.dart';
import '../painters/game_painter.dart';
import '../utils/image_loader.dart';
import '../utils/sound_manager.dart'; // Import lớp quản lý âm thanh.
import 'game_input.dart';
import 'game_updater.dart';
import '../models/leaderboard_manager.dart';

class GameController {
  // TickerProvider cần thiết cho AnimationController.
  final TickerProvider vsync;
  // Hàm callback để thông báo cho GameScreen vẽ lại (setState).
  final VoidCallback onUpdate;

  late AnimationController _animController;
  // Lưu trữ thời gian của frame trước để tính toán delta time (dt).
  Duration _lastTick = Duration.zero;

  // Các đối tượng quản lý trạng thái và vật lý game.
  Player? player;
  late PlatformManager platformManager;
  late Score score;
  late LeaderboardManager leaderboard;
  late SoundManager soundManager; // Đối tượng quản lý âm thanh.
  GameStatus status = GameStatus.menu;
  List<Obstacle> obstacles = [];

  // Vị trí camera (vị trí y trên cao nhất của màn hình).
  double cameraY = 0;
  Size screenSize = Size.zero;
  ui.Image? playerImage;

  // Trạng thái input từ bàn phím hoặc nút ảo.
  bool leftPressed = false;
  bool rightPressed = false;

  // Biến phục vụ vật lý và logic game.
  double fallTime = 0.0;
  bool hasLandedThisFrame = false;
  // Lưu trữ Context để điều hướng (ví dụ: mở Leaderboard).
  BuildContext? contextRef;
  
  GameController({required this.vsync, required this.onUpdate}) {
    // Khởi tạo các Manager.
    platformManager = PlatformManager();
    score = Score();
    leaderboard = LeaderboardManager();
    leaderboard.loadFromStorage();
    soundManager = SoundManager(); // Khởi tạo SoundManager.
    soundManager.init(); // Khởi tạo thư viện AudioPlayer.
    _startLoop();
    // Thêm handler cho bàn phím (HardwareKeyboard - API hiện tại của Flutter).
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  void dispose() {
    _animController.dispose();
    HardwareKeyboard.instance.removeHandler(_handleKey);
    soundManager.dispose(); // Giải phóng tài nguyên âm thanh.
  }

  void updateScreenSize(Size size) => screenSize = size;

  // Thiết lập vòng lặp game (Game Loop).
  void _startLoop() {
    _animController = AnimationController(
      vsync: vsync, 
      duration: const Duration(days: 9999) // Thời lượng rất dài để chạy liên tục.
    )..addListener(() {
        final elapsed = _animController.lastElapsedDuration ?? Duration.zero;
        _onTick(elapsed); // Gọi hàm xử lý mỗi khi frame được vẽ.
      });
    _animController.repeat(); // Bắt đầu lặp lại animation.
  }

  // Khởi tạo trạng thái cho một ván game mới.
  void startNewGame(BuildContext context) {
    contextRef = context;
    screenSize = MediaQuery.of(context).size;

    platformManager.platforms.clear();
    // Tạo các platforms ban đầu.
    platformManager.seedInitial(screenSize.width, screenSize.height);

    // Tạo Player tại vị trí trên platform đầu tiên.
    final firstPlatform = platformManager.platforms.first;
    player = Player(
      pos: Vector2(
        firstPlatform.rect.left + firstPlatform.rect.width / 2 - 22,
        firstPlatform.rect.top - 50
      ),
      width: 44,
      height: 44,
      jumpStrength: 650,
    );

    cameraY = player!.pos.y + 300;
    score.reset();
    status = GameStatus.playing;
    _lastTick = Duration.zero;
    fallTime = 0.0;
    leftPressed = false;
    rightPressed = false;

    _loadPlayerImage();
    _createObstacles();
    
    // Phát nhạc nền khi bắt đầu game.
    soundManager.playBackgroundMusic();
  }

  // Khôi phục game về trạng thái menu/sẵn sàng chơi lại.
  void resetGame() {
    status = GameStatus.menu;
    player = null;
    obstacles.clear();
    platformManager.platforms.clear();
    score.reset();
    _lastTick = Duration.zero;
    fallTime = 0.0;
    hasLandedThisFrame = false;
    leftPressed = false;
    rightPressed = false;

    // Dừng nhạc nền khi reset (nếu người dùng muốn quay lại menu).
    soundManager.stopBackgroundMusic();

    // Tự động gọi startNewGame nếu có context (được gọi từ nút Restart).
    if (contextRef != null) {
      startNewGame(contextRef!);
    }
  }

  // Tải ảnh nhân vật từ assets.
  void _loadPlayerImage() async {
    try {
      playerImage = await loadImage('assets/Screenshot (2).png');
    } catch (e) {
      debugPrint('Failed to load player image: $e');
    }
  }

  // Khởi tạo một số chướng ngại vật ban đầu.
  void _createObstacles() {
    obstacles = [
      Obstacle(
        pos: Offset(100, player!.pos.y - 400), 
        width: 50, 
        height: 30, 
        type: ObstacleType.spike, 
        moveRange: 200, 
        moveSpeed: 80
      ),
      // ... (và một obstacle khác)
    ];
  }

  // Đảm bảo luôn có chướng ngại vật mới xuất hiện khi camera di chuyển lên.
  void ensureObstacles() {
    // ... logic tạo chướng ngại vật ngẫu nhiên.
    // Loại bỏ chướng ngại vật đã ra khỏi màn hình.
    obstacles.removeWhere((o) => o.pos.dy > cameraY + screenSize.height + 500);
  }

  // Hàm xử lý input từ HardwareKeyboard (API mới).
  bool _handleKey(KeyEvent event) {
    handleKeyboardInput(event, this);
    return false; // Trả về false để cho phép input được xử lý tiếp (nếu cần).
  }

  // Hàm được gọi trong mỗi frame của game loop.
  void _onTick(Duration elapsed) {
    // Tính toán Delta Time (dt) - thời gian trôi qua giữa hai frame.
    double dt = 0;
    if (_lastTick != Duration.zero) {
      dt = (elapsed - _lastTick).inMilliseconds / 1000.0;
      // Giới hạn dt để tránh game bị lỗi khi có độ trễ lớn.
      dt = dt.clamp(0, 0.1); 
    }
    _lastTick = elapsed;

    // Chỉ cập nhật logic game khi đang chơi và dt > 0.
    if (status == GameStatus.playing && dt > 0) {
      updateGame(this, dt);
    }

    // Yêu cầu GameScreen vẽ lại.
    onUpdate();
  }

  // Widget để vẽ CustomPaint của game.
  Widget buildGameCanvas({required VoidCallback onTap}) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          // GamePainter chịu trách nhiệm vẽ tất cả các đối tượng.
          painter: GamePainter(
            player: player,
            platforms: platformManager.platforms,
            obstacles: obstacles,
            cameraY: cameraY,
            playerImage: playerImage,
          ),
        ),
      ),
    );
  }

  // Getters tiện lợi cho trạng thái game.
  bool get isMenu => status == GameStatus.menu;
  bool get isGameOver => status == GameStatus.gameOver;
  bool get isPlaying => !isMenu && !isGameOver;
}