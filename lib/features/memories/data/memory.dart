/// Một ảnh trong Memories. Giai đoạn 1 chỉ dùng với dữ liệu giả;
/// giai đoạn sau thêm hàm đọc từ bảng `memories`, giống Event.fromRow.
class Memory {
  final String id;
  final String imagePath;
  final String caption;
  final String authorName;
  final DateTime createdAt;
  final int reactionCount;
  final int commentCount;

  const Memory({
    required this.id,
    required this.imagePath,
    required this.caption,
    required this.authorName,
    required this.createdAt,
    this.reactionCount = 0,
    this.commentCount = 0,
  });
}
