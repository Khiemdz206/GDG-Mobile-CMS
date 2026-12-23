import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/memories/data/post_memory_helper.dart';

/// Khung xem trước ảnh vuông bo góc (theo phong cách GDGoC Memories trên Figma)
/// kèm dải ảnh mẫu để chọn nhanh trong Giai đoạn 1.
class MemoryPhotoPicker extends StatelessWidget {
  const MemoryPhotoPicker({
    super.key,
    required this.selectedPhoto,
    required this.samplePhotos,
    required this.captionPreview,
    required this.onSelectPhoto,
    required this.onClearPhoto,
    required this.onTapEmptyPreview,
  });

  final SampleMemoryPhoto? selectedPhoto;
  final List<SampleMemoryPhoto> samplePhotos;
  final String captionPreview;
  final ValueChanged<SampleMemoryPhoto> onSelectPhoto;
  final VoidCallback onClearPhoto;
  final VoidCallback onTapEmptyPreview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AspectRatio(aspectRatio: 1, child: _buildPreviewCard()),
        const SizedBox(height: 14),
        SizedBox(
          height: 68,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: samplePhotos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (BuildContext context, int index) {
              final SampleMemoryPhoto photo = samplePhotos[index];
              final bool isSelected =
                  selectedPhoto?.assetPath == photo.assetPath;
              return _buildThumbnailTile(photo: photo, isSelected: isSelected);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewCard() {
    final SampleMemoryPhoto? photo = selectedPhoto;
    if (photo == null) {
      return Material(
        color: AppColors.lightGrey.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTapEmptyPreview,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.add_rounded, size: 54, color: Colors.black87),
                const SizedBox(height: 10),
                Text(
                  'Chọn hoặc chụp ảnh để xem trước',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.subtitle1.copyWith(
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Hỗ trợ jpg, png, webp, heic · tối đa 5 MB',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.subtitle2.copyWith(
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final String trimmedCaption = captionPreview.trim();

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            photo.assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: AppColors.lightGrey,
              alignment: Alignment.center,
              child: const Icon(
                Icons.broken_image_outlined,
                size: 48,
                color: AppColors.grey,
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${photo.fileName} · ${photo.formattedSize}',
                style: AppTextStyles.subtitle2.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Material(
              color: Colors.black.withValues(alpha: 0.55),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onClearPhoto,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.close, size: 18, color: AppColors.white),
                ),
              ),
            ),
          ),
          if (trimmedCaption.isNotEmpty)
            Positioned(
              left: 20,
              right: 20,
              bottom: 16,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.58),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    trimmedCaption,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title2.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildThumbnailTile({
    required SampleMemoryPhoto photo,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => onSelectPhoto(photo),
      child: Container(
        width: 68,
        height: 68,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.lightGrey,
            width: isSelected ? 3 : 1.2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.asset(
            photo.assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: AppColors.lightGrey,
              alignment: Alignment.center,
              child: const Icon(
                Icons.image_outlined,
                size: 22,
                color: AppColors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
