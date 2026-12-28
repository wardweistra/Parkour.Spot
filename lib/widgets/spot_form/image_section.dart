import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/resized_spot_image_provider.dart';
import '../full_screen_photo_viewer.dart';
import '../memory_image_preview.dart';

class SpotImageSection extends StatelessWidget {
  final List<Uint8List?> selectedImageBytes;
  final List<String> existingImageUrls;
  final void Function() onPickFromGallery;
  final void Function() onTakePhoto;
  final void Function(int) onRemoveSelectedAt;
  final void Function(int) onRemoveExistingAt;
  final void Function(int, int)? onReorderExisting;
  final void Function(int, int)? onReorderSelected;
  final String? sectionTitle;
  final bool showRequiredIndicator;
  final bool showAddButtons;
  final bool isProcessingImages;
  final String? processingMessage;

  const SpotImageSection({
    super.key,
    required this.selectedImageBytes,
    this.existingImageUrls = const <String>[],
    required this.onPickFromGallery,
    required this.onTakePhoto,
    required this.onRemoveSelectedAt,
    required this.onRemoveExistingAt,
    this.onReorderExisting,
    this.onReorderSelected,
    this.sectionTitle,
    this.showRequiredIndicator = true,
    this.showAddButtons = true,
    this.isProcessingImages = false,
    this.processingMessage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  sectionTitle ?? l10n.addSpotImagesSectionTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (showRequiredIndicator) ...[
                  const SizedBox(width: 8),
                  Text(
                    '*',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),

            // Existing images (for edit mode)
            if (existingImageUrls.isNotEmpty) ...[
              if (onReorderExisting != null)
                _buildReorderableImageGrid(
                  context,
                  items: existingImageUrls,
                  isExisting: true,
                  onRemove: onRemoveExistingAt,
                  onReorder: onReorderExisting!,
                )
              else
                Builder(
                  builder: (context) {
                    final duplicateUrls = _findDuplicateUrls(existingImageUrls);
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(existingImageUrls.length, (
                        index,
                      ) {
                        final url = existingImageUrls[index];
                        final isDuplicate = duplicateUrls.contains(url);
                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: isDuplicate
                                ? Border.all(color: Colors.orange, width: 3)
                                : null,
                          ),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  url,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              _buildOpenPhotoButton(
                                context,
                                index: index,
                                isExisting: true,
                              ),
                              if (isDuplicate)
                                Positioned(
                                  top: 6,
                                  left: 6,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.warning,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Material(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(20),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () => onRemoveExistingAt(index),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Icon(
                                        Icons.delete,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    );
                  },
                ),
              const SizedBox(height: 12),
              const Divider(height: 24),
            ],

            // Newly selected images (before upload)
            if (selectedImageBytes.isNotEmpty) ...[
              if (onReorderSelected != null)
                _buildReorderableImageGrid(
                  context,
                  items: selectedImageBytes,
                  isExisting: false,
                  onRemove: onRemoveSelectedAt,
                  onReorder: onReorderSelected!,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (int i = 0; i < selectedImageBytes.length; i++)
                      _buildSelectedImageBytes(context, i),
                  ],
                ),
              const SizedBox(height: 12),
            ],

            if (isProcessingImages) ...[
              Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      processingMessage ?? l10n.publicProfileProcessingImage,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            if (showAddButtons)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isProcessingImages ? null : onPickFromGallery,
                      icon: const Icon(Icons.photo_library),
                      label: Text(l10n.addSpotGalleryButton),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isProcessingImages ? null : onTakePhoto,
                      icon: const Icon(Icons.camera_alt),
                      label: Text(l10n.addSpotCameraButton),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedImageBytes(BuildContext context, int index) {
    final bytes = selectedImageBytes[index];
    if (bytes == null) return const SizedBox.shrink();
    return Stack(
      children: [
        MemoryImagePreview(bytes: bytes, size: 120, borderRadius: 12),
        _buildOpenPhotoButton(context, index: index, isExisting: false),
        Positioned(
          top: 6,
          right: 6,
          child: Material(
            color: Colors.black.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onRemoveSelectedAt(index),
              child: const Padding(
                padding: EdgeInsets.all(4.0),
                child: Icon(Icons.close, size: 18, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Covers a thumbnail so tapping it opens the full-screen viewer. Must sit
  /// below the delete button and drag handle in the thumbnail's stack.
  Widget _buildOpenPhotoButton(
    BuildContext context, {
    required int index,
    required bool isExisting,
  }) {
    return Positioned.fill(
      child: Semantics(
        button: true,
        label: AppLocalizations.of(context)!.imageSectionViewPhoto,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () =>
                _openPhoto(context, index: index, isExisting: isExisting),
          ),
        ),
      ),
    );
  }

  /// Opens the viewer on the tapped photo, with every photo in the form
  /// (saved ones first, then newly selected ones) available to swipe through.
  void _openPhoto(
    BuildContext context, {
    required int index,
    required bool isExisting,
  }) {
    final selectedBefore = selectedImageBytes.take(index).nonNulls.length;
    Navigator.of(context).push(
      MaterialPageRoute<int>(
        builder: (context) => FullScreenPhotoViewer(
          images: [
            for (final url in existingImageUrls)
              ResizedSpotImageProvider.fromUrl(url),
            for (final bytes in selectedImageBytes.nonNulls) MemoryImage(bytes),
          ],
          initialIndex: isExisting
              ? index
              : existingImageUrls.length + selectedBefore,
        ),
      ),
    );
  }

  // Helper method to find duplicate URLs
  Set<String> _findDuplicateUrls(List<String> urls) {
    final seen = <String>{};
    final duplicates = <String>{};

    for (final url in urls) {
      if (seen.contains(url)) {
        duplicates.add(url);
      } else {
        seen.add(url);
      }
    }

    return duplicates;
  }

  Widget _buildReorderableImageGrid(
    BuildContext context, {
    required List<dynamic> items,
    required bool isExisting,
    required void Function(int) onRemove,
    required void Function(int, int) onReorder,
  }) {
    // Find duplicate URLs for existing images
    final duplicateUrls = isExisting && items.isNotEmpty
        ? _findDuplicateUrls(items.cast<String>())
        : <String>{};

    return SizedBox(
      height: 120,
      child: ReorderableListView(
        scrollDirection: Axis.horizontal,
        buildDefaultDragHandles: false,
        proxyDecorator: (child, index, animation) {
          // Return child directly without default Material wrapper to avoid white background
          return child;
        },
        // newIndex is already adjusted for the removed item.
        onReorderItem: (oldIndex, newIndex) => onReorder(oldIndex, newIndex),
        children: List.generate(items.length, (index) {
          final item = items[index];
          // Use index-based keys to preserve duplicates (same URL can appear multiple times)
          final key = isExisting
              ? ValueKey<String>('existing_$index')
              : ValueKey<String>('selected_$index');
          final isDuplicate =
              isExisting && duplicateUrls.contains(item as String);
          return _buildReorderableImageItem(
            context,
            key: key,
            item: item,
            index: index,
            isExisting: isExisting,
            isDuplicate: isDuplicate,
            onRemove: onRemove,
          );
        }),
      ),
    );
  }

  Widget _buildReorderableImageItem(
    BuildContext context, {
    required Key key,
    required dynamic item,
    required int index,
    required bool isExisting,
    bool isDuplicate = false,
    required void Function(int) onRemove,
  }) {
    return Container(
      key: key,
      width: 120,
      height: 120,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDuplicate
              ? Colors.orange
              : Colors.grey.withValues(alpha: 0.3),
          width: isDuplicate ? 3 : 1,
        ),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: isExisting
                ? Image.network(
                    item as String,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                  )
                : item != null
                ? MemoryImagePreview(
                    bytes: item as Uint8List,
                    size: 120,
                    borderRadius: 12,
                  )
                : const SizedBox.shrink(),
          ),
          if (item != null)
            _buildOpenPhotoButton(
              context,
              index: index,
              isExisting: isExisting,
            ),
          // Duplicate warning indicator
          if (isDuplicate)
            Positioned(
              top: 6,
              left: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning, size: 16, color: Colors.white),
              ),
            ),
          // Delete button
          Positioned(
            top: 6,
            right: 6,
            child: Material(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onRemove(index),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Icon(
                    isExisting ? Icons.delete : Icons.close,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          // Custom drag handle at bottom center with styled background
          Positioned(
            bottom: 6,
            left: 0,
            right: 0,
            child: Center(
              child: ReorderableDragStartListener(
                index: index,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 4.0,
                  ),
                  child: const Icon(
                    Icons.drag_handle,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
