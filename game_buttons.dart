import 'package:flutter/material.dart';

/// NÚT CƠ SỞ (Abstract Widget cho nút bấm có trạng thái giữ)
abstract class GameButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressedDown; // Hành động khi NGÓN TAY CHẠM XUỐNG
  final VoidCallback? onPressedUp; // Hành động khi NGÓN TAY NHẤC LÊN

  const GameButton({
    required this.icon,
    required this.onPressedDown,
    this.onPressedUp,
    super.key,
  });
}

class _GameButtonState extends State<GameButton> {
  bool _isPressed = false; // Trạng thái nút đang được nhấn

  @override
  Widget build(BuildContext context) {
    // Listener cho phép nhận sự kiện chạm xuống và chạm lên,
    // cần thiết để mô phỏng việc "giữ" nút điều khiển.
    return Listener(
      onPointerDown: (_) {
        if (!_isPressed) {
          setState(() => _isPressed = true); // Cập nhật trạng thái và màu sắc
          widget.onPressedDown(); // Báo cho GameController: "Bắt đầu di chuyển"
        }
      },
      onPointerUp: (_) {
        if (_isPressed) {
          setState(() => _isPressed = false); // Cập nhật trạng thái và màu sắc
          widget.onPressedUp?.call(); // Báo cho GameController: "Dừng di chuyển"
        }
      },
      onPointerCancel: (_) {
        // Xử lý trường hợp chạm bị hủy (ví dụ: kéo ra khỏi vùng, app bị chuyển focus)
        if (_isPressed) {
          setState(() => _isPressed = false);
          widget.onPressedUp?.call();
        }
      },
      child: Container(
        // Thiết kế trực quan của nút
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          // Thay đổi màu khi nút được nhấn
          color: _isPressed ? Colors.white38 : Colors.white24,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: _isPressed ? Colors.white70 : Colors.white54, 
            width: 2
          ),
        ),
        child: Icon(
          widget.icon, 
          color: Colors.white, 
          size: 28
        ),
      ),
    );
  }
}

/// NÚT CỤ THỂ: Trái
class LeftButton extends GameButton {
  const LeftButton({
    required super.onPressedDown,
    required super.onPressedUp,
    super.key,
  }) : super(icon: Icons.arrow_left);

  @override
  State<GameButton> createState() => _GameButtonState();
}

/// NÚT CỤ THỂ: Phải
class RightButton extends GameButton {
  const RightButton({
    required super.onPressedDown,
    required super.onPressedUp,
    super.key,
  }) : super(icon: Icons.arrow_right);

  @override
  State<GameButton> createState() => _GameButtonState();
}

/// CỤM NÚT: Xếp chồng Nút Trái & Phải
class GameButtonsOverlay extends StatelessWidget {
  final bool visible;
  final VoidCallback onLeftDown;
  final VoidCallback onLeftUp;
  final VoidCallback onRightDown;
  final VoidCallback onRightUp;

  const GameButtonsOverlay({
    required this.visible,
    required this.onLeftDown,
    required this.onLeftUp,
    required this.onRightDown,
    required this.onRightUp,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Không hiển thị gì nếu không cần thiết.
    if (!visible) return const SizedBox.shrink();

    return Stack(
      children: [
        // Nút trái - góc dưới trái
        Positioned(
          bottom: 30,
          left: 20,
          child: LeftButton(onPressedDown: onLeftDown, onPressedUp: onLeftUp),
        ),
        // Nút phải - góc dưới phải
        Positioned(
          bottom: 30,
          right: 20,
          child: RightButton(onPressedDown: onRightDown, onPressedUp: onRightUp),
        ),
      ],
    );
  }
}