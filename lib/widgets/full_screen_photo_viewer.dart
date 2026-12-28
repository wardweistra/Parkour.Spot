import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../l10n/app_localizations.dart';

/// Full-screen, zoomable photo gallery. Pops with the index of the photo that
/// was showing when it is closed.
class FullScreenPhotoViewer extends StatefulWidget {
  final List<ImageProvider> images;
  final int initialIndex;

  const FullScreenPhotoViewer({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullScreenPhotoViewer> createState() => _FullScreenPhotoViewerState();
}

class _FullScreenPhotoViewerState extends State<FullScreenPhotoViewer> {
  late PageController _pageController;
  late int _currentIndex;
  static const int _virtualPageMultiplier = 1000;
  late int _virtualInitialPage;

  bool get _hasMultiple => widget.images.length > 1;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    // Start at a middle position in the virtual pages to allow scrolling in both directions.
    // The virtual page must satisfy: virtualPage % length == initialIndex, otherwise we'd show
    // the wrong image (e.g. page 1000 with 7 images shows 1000%7=6, not 0).
    final length = widget.images.length;
    final basePage = (length > 0)
        ? (_virtualPageMultiplier ~/ length) * length
        : _virtualPageMultiplier;
    _virtualInitialPage = _hasMultiple ? basePage + widget.initialIndex : 0;
    _pageController = PageController(initialPage: _virtualInitialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int virtualIndex) {
    if (!_hasMultiple) return;
    // Map virtual page index to actual image index using modulo
    final actualIndex = virtualIndex % widget.images.length;

    setState(() {
      _currentIndex = actualIndex;
    });

    // If we're getting close to the boundaries, jump to the middle to allow continuous scrolling
    // This prevents running out of pages in either direction
    final lowerBound = _virtualPageMultiplier ~/ 2;
    final upperBound = _virtualPageMultiplier * 2 - 100;
    if (virtualIndex < lowerBound || virtualIndex > upperBound) {
      // Jump to a safe middle position without animation.
      // Must use basePage + actualIndex so the modulo maps correctly.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController.hasClients && widget.images.isNotEmpty) {
          final length = widget.images.length;
          final basePage = (_virtualPageMultiplier ~/ length) * length;
          final newVirtualPage = basePage + actualIndex;
          _pageController.jumpToPage(newVirtualPage);
        }
      });
    }
  }

  int _getActualIndex(int virtualIndex) {
    return virtualIndex % widget.images.length;
  }

  void _goToPrevious() {
    if (!_hasMultiple) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToNext() {
    if (!_hasMultiple) return;
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _goToPrevious();
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
          _goToNext();
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).pop(_currentIndex);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        // Center the photo on the whole screen, not below the bar.
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(_currentIndex),
          ),
          title: Text(
            AppLocalizations.of(context)!.spotDetailGalleryPageIndicator(
              _currentIndex + 1,
              widget.images.length,
            ),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        body: Stack(
          children: [
            PhotoViewGallery.builder(
              scrollPhysics: const BouncingScrollPhysics(),
              builder: (BuildContext context, int virtualIndex) {
                // Map virtual index to actual image index
                final actualIndex = _getActualIndex(virtualIndex);
                return PhotoViewGalleryPageOptions(
                  imageProvider: widget.images[actualIndex],
                  initialScale: PhotoViewComputedScale.contained,
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 2,
                );
              },
              // Use a large item count to enable infinite scrolling
              itemCount: _hasMultiple ? _virtualPageMultiplier * 2 : 1,
              loadingBuilder: (context, event) => Center(
                child: CircularProgressIndicator(
                  value: event == null
                      ? 0
                      : event.cumulativeBytesLoaded / event.expectedTotalBytes!,
                ),
              ),
              pageController: _pageController,
              onPageChanged: _onPageChanged,
              backgroundDecoration: const BoxDecoration(color: Colors.black),
            ),
            // Left navigation arrow
            if (_hasMultiple)
              Positioned(
                left: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Material(
                    color: Colors.black26,
                    shape: const CircleBorder(),
                    child: IconButton(
                      icon: const Icon(
                        Icons.chevron_left,
                        size: 40,
                        color: Colors.white,
                      ),
                      onPressed: _goToPrevious,
                    ),
                  ),
                ),
              ),
            // Right navigation arrow
            if (_hasMultiple)
              Positioned(
                right: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Material(
                    color: Colors.black26,
                    shape: const CircleBorder(),
                    child: IconButton(
                      icon: const Icon(
                        Icons.chevron_right,
                        size: 40,
                        color: Colors.white,
                      ),
                      onPressed: _goToNext,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
