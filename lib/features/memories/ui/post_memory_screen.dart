import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/memories/data/fake_memories.dart';
import 'package:gdgocms/features/memories/data/memory.dart';
import 'package:gdgocms/features/memories/data/post_memory_helper.dart';
import 'package:gdgocms/features/memories/ui/widgets/memory_photo_picker.dart';

/// Issue #18 (Kiên). Màn hình chụp/chọn ảnh và đăng lên Memories (Giai đoạn 1).
///
/// Giai đoạn 1 dùng bộ ảnh mẫu trong `assets/images/` và thêm ảnh mới vào đầu
/// danh sách [fakeMemories] trên máy, chưa nối Supabase Storage.
class PostMemoryScreen extends StatefulWidget {
  const PostMemoryScreen({
    super.key,
    this.targetMemories,
    this.samplePhotos = kSampleMemoryPhotos,
  });

  /// Danh sách nhận ảnh mới khi bấm Đăng (mặc định là [fakeMemories]).
  final List<Memory>? targetMemories;

  /// Bộ ảnh mẫu dùng để chọn/xem trước trong Giai đoạn 1.
  final List<SampleMemoryPhoto> samplePhotos;

  @override
  State<PostMemoryScreen> createState() => _PostMemoryScreenState();
}

class _PostMemoryScreenState extends State<PostMemoryScreen> {
  final TextEditingController _captionController = TextEditingController();

  SampleMemoryPhoto? _selectedPhoto;
  int _captureCursor = 0;
  String? _errorMessage;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _selectPhoto(SampleMemoryPhoto photo) {
    setState(() {
      _selectedPhoto = photo;
      _errorMessage = null;
    });
  }

  void _clearPhoto() {
    setState(() {
      _selectedPhoto = null;
      _errorMessage = null;
    });
  }

  void _handleSimulateCapture() {
    if (widget.samplePhotos.isEmpty) {
      setState(() {
        _errorMessage = 'Không có ảnh mẫu khả dụng để chụp thử.';
      });
      return;
    }

    final SampleMemoryPhoto photo =
        widget.samplePhotos[_captureCursor % widget.samplePhotos.length];
    _captureCursor++;
    _selectPhoto(photo);
    _showSnackBar(
      'Đã chụp ảnh mẫu "${photo.label}" (camera thật sẽ nối ở Giai đoạn 2).',
    );
  }

  Future<void> _openSampleGallerySheet() async {
    final SampleMemoryPhoto?
    picked = await showModalBottomSheet<SampleMemoryPhoto>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Chọn ảnh mẫu (Giai đoạn 1)',
                  style: AppTextStyles.title1.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Thư viện ảnh trên máy sẽ kết nối bằng image_picker ở Giai đoạn 2.',
                  style: AppTextStyles.subtitle2,
                ),
                const SizedBox(height: 12),
                ...widget.samplePhotos.map(
                  (SampleMemoryPhoto photo) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        photo.assetPath,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      photo.label,
                      style: AppTextStyles.title2.copyWith(color: Colors.black),
                    ),
                    subtitle: Text(
                      '${photo.fileName} · ${photo.formattedSize}',
                      style: AppTextStyles.subtitle2,
                    ),
                    onTap: () => Navigator.of(sheetContext).pop(photo),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null && mounted) {
      _selectPhoto(picked);
    }
  }

  void _handlePost() {
    try {
      final Memory created = createMemoryDraft(
        imagePath: _selectedPhoto?.assetPath,
        sizeBytes: _selectedPhoto?.sizeBytes,
        caption: _captionController.text,
      );
      final List<Memory> list = widget.targetMemories ?? fakeMemories;
      prependFakeMemory(created, target: list);

      setState(() {
        _errorMessage = null;
        _captionController.clear();
      });

      _showSnackBar(
        'Đã đăng ảnh vào đầu danh sách mẫu (${list.length} ảnh — Giai đoạn 1 chưa tải lên Supabase Storage).',
      );

      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(created);
      }
    } on FormatException catch (error) {
      setState(() {
        _errorMessage = error.message;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final int captionLength = _captionController.text.trim().length;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.black,
        title: Text(
          'GDGoC Memories',
          style: AppTextStyles.h3.copyWith(
            color: Colors.black,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  MemoryPhotoPicker(
                    selectedPhoto: _selectedPhoto,
                    samplePhotos: widget.samplePhotos,
                    captionPreview: _captionController.text,
                    onSelectPhoto: _selectPhoto,
                    onClearPhoto: _clearPhoto,
                    onTapEmptyPreview: _openSampleGallerySheet,
                  ),
                  if (_errorMessage != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage!,
                      style: AppTextStyles.title2.copyWith(
                        color: AppColors.red,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextField(
                    controller: _captionController,
                    maxLines: 2,
                    minLines: 1,
                    onChanged: (_) => setState(() => _errorMessage = null),
                    style: AppTextStyles.subtitle1.copyWith(
                      color: Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Thêm chú thích cho khoảnh khắc này...',
                      hintStyle: AppTextStyles.subtitle1.copyWith(
                        color: AppColors.grey.withValues(alpha: 0.7),
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      counterText: '$captionLength/$kMaxMemoryCaptionLength',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Colors.black87),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Colors.black87),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCaptureActionBar(),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _handlePost,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Đăng',
                        style: AppTextStyles.title1.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCaptureActionBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        _buildSideActionButton(
          icon: Icons.photo_library_outlined,
          label: 'Thư viện',
          onTap: _openSampleGallerySheet,
        ),
        GestureDetector(
          onTap: _handleSimulateCapture,
          child: Semantics(
            button: true,
            label: 'Chụp ảnh',
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightGrey,
                border: Border.all(color: AppColors.yellow, width: 5),
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                color: Colors.black87,
                size: 26,
              ),
            ),
          ),
        ),
        _buildSideActionButton(
          icon: Icons.delete_outline,
          label: 'Xoá ảnh',
          onTap: _selectedPhoto == null ? null : _clearPhoto,
        ),
      ],
    );
  }

  Widget _buildSideActionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    final Color color = onTap == null ? AppColors.lightGrey : Colors.black87;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(label, style: AppTextStyles.title3.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
