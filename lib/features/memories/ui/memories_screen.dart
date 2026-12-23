import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/memories/data/fake_memories.dart';
import 'package:gdgocms/features/memories/data/memory.dart';

/// Sắp xếp danh sách kỷ niệm theo thời gian tạo giảm dần (mới nhất trước).
/// Trả về danh sách mới để không làm thay đổi dữ liệu gốc.
List<Memory> sortMemoriesNewestFirst(List<Memory> memories) {
  final sorted = List<Memory>.of(memories);
  sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return sorted;
}

/// Issue #10 (Minh). Tab Memories: lưới ảnh 3 cột, đọc từ data/fake_memories.dart.
/// Màn này nằm trong tab giữa của HomeScreen nên không có AppBar hay BottomBar riêng.
class MemoriesScreen extends StatelessWidget {
  final List<Memory>? memories;

  const MemoriesScreen({super.key, this.memories});

  static const double _tileRadius = 20;
  static const double _gridSpacing = 16;

  @override
  Widget build(BuildContext context) {
    final sortedMemories = sortMemoriesNewestFirst(memories ?? fakeMemories);

    return ColoredBox(
      color: AppColors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'GDGoC Memories',
                textAlign: TextAlign.center,
                style: AppTextStyles.h3.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: sortedMemories.isEmpty
                  ? const _EmptyMemoriesView(tileRadius: _tileRadius)
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: _gridSpacing,
                            mainAxisSpacing: _gridSpacing,
                            childAspectRatio: 1,
                          ),
                      itemCount: sortedMemories.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return const _AddMemoryTile(tileRadius: _tileRadius);
                        }
                        return _MemoryGridTile(
                          memory: sortedMemories[index - 1],
                          tileRadius: _tileRadius,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddMemoryTile extends StatelessWidget {
  final double tileRadius;

  const _AddMemoryTile({required this.tileRadius});

  @override
  Widget build(BuildContext context) {
    // Nút '+' chỉ hiển thị theo phạm vi giai đoạn 1; chức năng đăng ảnh làm ở #18.
    return Semantics(
      label: 'Thêm kỷ niệm',
      button: true,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.lightGrey,
          borderRadius: BorderRadius.circular(tileRadius),
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.add, size: 36, color: Colors.black87),
      ),
    );
  }
}

class _MemoryGridTile extends StatelessWidget {
  final Memory memory;
  final double tileRadius;

  const _MemoryGridTile({required this.memory, required this.tileRadius});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(tileRadius),
      child: Image.asset(
        memory.imagePath,
        fit: BoxFit.cover,
        semanticLabel: memory.caption,
        errorBuilder: (context, error, stackTrace) {
          return const ColoredBox(
            color: AppColors.lightGrey,
            child: Center(
              child: Icon(Icons.broken_image_outlined, color: AppColors.grey),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyMemoriesView extends StatelessWidget {
  final double tileRadius;

  const _EmptyMemoriesView({required this.tileRadius});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 96,
              height: 96,
              child: _AddMemoryTile(tileRadius: tileRadius),
            ),
            const SizedBox(height: 16),
            Text('Chưa có kỷ niệm nào', style: AppTextStyles.body1),
            const SizedBox(height: 6),
            Text(
              'Bấm nút + để chia sẻ ảnh đầu tiên của CLB.',
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle2,
            ),
          ],
        ),
      ),
    );
  }
}
