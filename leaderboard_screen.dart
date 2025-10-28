import 'package:flutter/material.dart';
import 'models/leaderboard_manager.dart';

class LeaderboardScreen extends StatelessWidget {
  final LeaderboardManager leaderboard;
  
  const LeaderboardScreen({required this.leaderboard, super.key});
  
  @override
  Widget build(BuildContext context) {
    // Lấy 10 điểm cao nhất.
    final entries = leaderboard.getTop10();
    
    return Scaffold(
      body: Container(
        // Thiết lập gradient nền.
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF001848), // Màu xanh đậm
              Color(0xFF000010), // Màu gần như đen
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Thanh tiêu đề và nút quay lại.
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Nút Quay lại.
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        '醇 TOP 10 SCORES',
                        textAlign: TextAlign.center,
                        // ... Style.
                      ),
                    ),
                    const SizedBox(width: 48), // Khoảng trống cân đối với IconButton.
                  ],
                ),
              ),
              
              // Nội dung Bảng xếp hạng.
              Expanded(
                child: entries.isEmpty
                    // Hiển thị thông báo nếu chưa có điểm nào.
                    ? const Center(
                        child: Text(
                          'No scores yet!\nStart playing to set a record! 式',
                          // ... Style.
                        ),
                      )
                    // Hiển thị danh sách điểm số.
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          // Gọi hàm build từng mục trong danh sách.
                          return _buildLeaderboardItem(
                            rank: index + 1,
                            score: entry.score,
                            date: entry.date,
                          );
                        },
                      ),
              ),
              
              // Nút Clear All.
              if (entries.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Hiện hộp thoại xác nhận trước khi xóa.
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Clear Leaderboard?'),
                          content: const Text(
                            'This will delete all scores permanently.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                leaderboard.clear(); // Xóa tất cả điểm.
                                Navigator.pop(context); // Đóng AlertDialog.
                                Navigator.pop(context); // Quay lại màn hình game.
                              },
                              child: const Text(
                                'Clear',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Clear All'),
                    // ... Style.
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  // Hàm xây dựng giao diện cho mỗi mục điểm số.
  Widget _buildLeaderboardItem({
    required int rank,
    required int score,
    required DateTime date,
  }) {
    // Logic xác định màu sắc và biểu tượng Huy chương (Vàng, Bạc, Đồng).
    Color rankColor;
    String medal;
    if (rank == 1) {
      rankColor = const Color(0xFFFFD700); // Vàng
      medal = '･;
    } else if (rank == 2) {
      rankColor = const Color(0xFFC0C0C0); // Bạc
      medal = '･;
    } else if (rank == 3) {
      rankColor = const Color(0xFFCD7F32); // Đồng
      medal = '･;
    } else {
      rankColor = Colors.white70;
      medal = '#$rank';
    }
    
    return Container(
      // ... Style hộp chứa điểm số.
      child: Row(
        children: [
          // Hiển thị Rank/Huy chương.
          SizedBox(
            width: 50,
            child: Text(
              medal,
              // ... Style.
            ),
          ),
          
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hiển thị điểm số.
                Text(
                  score.toString(),
                  // ... Style.
                ),
                const SizedBox(height: 4),
                // Hiển thị ngày chơi.
                Text(
                  _formatDate(date),
                  // ... Style.
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // Hàm định dạng ngày tháng sang chuỗi dễ đọc.
  String _formatDate(DateTime date) {
    // ... Logic định dạng.
    return '$month $day, $year - $hour:$minute';
  }
}