import 'package:gdgocms/features/memories/data/fake_memories.dart';
import 'package:gdgocms/features/memories/data/memory.dart';

/// Giới hạn dung lượng ảnh theo migration `20261204000000_memories.sql` (5 MB).
const int kMaxMemoryImageBytes = 5 * 1024 * 1024;

/// Giới hạn độ dài chú thích theo cột `caption` trong bảng `memories`.
const int kMaxMemoryCaptionLength = 500;

/// Các phần mở rộng ảnh được bucket `memories` chấp nhận.
const Set<String> kAllowedMemoryImageExtensions = <String>{
  'jpg',
  'jpeg',
  'png',
  'webp',
  'heic',
};

/// Ảnh mẫu có sẵn trong `assets/images/` dùng cho Giai đoạn 1 (chưa gắn camera/thư viện thật).
class SampleMemoryPhoto {
  const SampleMemoryPhoto({
    required this.label,
    required this.assetPath,
    required this.fileName,
    required this.sizeBytes,
  });

  final String label;
  final String assetPath;
  final String fileName;
  final int sizeBytes;

  /// Hiển thị dung lượng gọn theo KB hoặc MB.
  String get formattedSize {
    if (sizeBytes >= 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(sizeBytes / 1024).round()} KB';
  }
}

/// Danh sách ảnh mẫu Giai đoạn 1 để thành viên chọn xem trước và đăng thử.
const List<SampleMemoryPhoto> kSampleMemoryPhotos = <SampleMemoryPhoto>[
  SampleMemoryPhoto(
    label: 'Buổi ra mắt CLB',
    assetPath: 'assets/images/gdg.jpg',
    fileName: 'gdg.jpg',
    sizeBytes: 320 * 1024,
  ),
  SampleMemoryPhoto(
    label: 'Workshop GDG',
    assetPath: 'assets/images/gdgsc.jpg',
    fileName: 'gdgsc.jpg',
    sizeBytes: 410 * 1024,
  ),
  SampleMemoryPhoto(
    label: 'Logo mới',
    assetPath: 'assets/images/gdgsc_new.png',
    fileName: 'gdgsc_new.png',
    sizeBytes: 185 * 1024,
  ),
  SampleMemoryPhoto(
    label: 'Họp team',
    assetPath: 'assets/images/teamwork.png',
    fileName: 'teamwork.png',
    sizeBytes: 270 * 1024,
  ),
];

/// Lấy phần mở rộng (chữ thường, không kèm dấu chấm) từ tên hoặc đường dẫn file.
String extractImageExtension(String fileNameOrPath) {
  final String trimmed = fileNameOrPath.trim();
  final int dotIndex = trimmed.lastIndexOf('.');
  if (dotIndex < 0 || dotIndex == trimmed.length - 1) {
    return '';
  }
  return trimmed.substring(dotIndex + 1).toLowerCase();
}

/// Kiểm tra ảnh được chọn trước khi đăng: không rỗng, đúng định dạng và <= 5 MB.
String? validateMemoryImage({
  required String? fileNameOrPath,
  required int? sizeBytes,
}) {
  final String trimmed = (fileNameOrPath ?? '').trim();
  if (trimmed.isEmpty) {
    return 'Vui lòng chọn hoặc chụp một ảnh trước khi đăng.';
  }

  final String extension = extractImageExtension(trimmed);
  if (!kAllowedMemoryImageExtensions.contains(extension)) {
    return 'Định dạng ảnh không hợp lệ. Chỉ hỗ trợ jpg, png, webp, heic.';
  }

  if (sizeBytes == null || sizeBytes <= 0) {
    return 'Không đọc được dung lượng ảnh.';
  }
  if (sizeBytes > kMaxMemoryImageBytes) {
    return 'Ảnh vượt quá giới hạn 5 MB. Vui lòng chọn ảnh nhẹ hơn.';
  }

  return null;
}

/// Kiểm tra độ dài chú thích (cho phép để trống, tối đa 500 ký tự).
String? validateMemoryCaption(String? caption) {
  final String trimmed = (caption ?? '').trim();
  if (trimmed.length > kMaxMemoryCaptionLength) {
    return 'Chú thích tối đa $kMaxMemoryCaptionLength ký tự.';
  }
  return null;
}

/// Tạo đường dẫn lưu trong bucket `memories` theo quy ước `<userId>/<fileName>`.
String buildMemoryStoragePath({
  required String userId,
  required String fileName,
}) {
  final String cleanUserId = userId.trim();
  final String cleanFileName = fileName.trim().replaceAll('\\', '/');
  if (cleanUserId.isEmpty || cleanFileName.isEmpty) {
    throw const FormatException('Thiếu mã người đăng hoặc tên file ảnh.');
  }
  if (cleanUserId.contains('/') || cleanFileName.contains('/')) {
    throw const FormatException('Đường dẫn lưu ảnh không hợp lệ.');
  }
  return '$cleanUserId/$cleanFileName';
}

/// Kiểm tra dữ liệu đăng ảnh và tạo đối tượng [Memory] cho Giai đoạn 1.
///
/// Ném [FormatException] với thông báo tiếng Việt nếu ảnh hoặc chú thích sai quy tắc.
Memory createMemoryDraft({
  required String? imagePath,
  required int? sizeBytes,
  required String caption,
  String authorName = 'Bạn',
  DateTime? now,
}) {
  final String? imageError = validateMemoryImage(
    fileNameOrPath: imagePath,
    sizeBytes: sizeBytes,
  );
  if (imageError != null) {
    throw FormatException(imageError);
  }

  final String? captionError = validateMemoryCaption(caption);
  if (captionError != null) {
    throw FormatException(captionError);
  }

  final DateTime timestamp = now ?? DateTime.now();
  final String cleanAuthor = authorName.trim().isEmpty
      ? 'Bạn'
      : authorName.trim();

  return Memory(
    id: 'fake-${timestamp.microsecondsSinceEpoch}',
    imagePath: imagePath!.trim(),
    caption: caption.trim(),
    authorName: cleanAuthor,
    createdAt: timestamp,
  );
}

/// Chèn ảnh mới lên đầu danh sách Memories giả (mới nhất hiện trước).
Memory prependFakeMemory(Memory memory, {List<Memory>? target}) {
  final List<Memory> list = target ?? fakeMemories;
  list.insert(0, memory);
  return memory;
}
