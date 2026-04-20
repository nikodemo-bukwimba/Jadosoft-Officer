// === FILE: lib/features/visit/presentation/widgets/visit_image_viewer.dart ===
import 'package:flutter/material.dart';

/// Full-screen pinch-to-zoom image viewer.
/// Push as a route or show as a dialog.
class VisitImageViewer extends StatelessWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const VisitImageViewer({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
  });

  static Future<void> show(
    BuildContext context, {
    required List<String> imageUrls,
    int initialIndex = 0,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (_, __, ___) => VisitImageViewer(
          imageUrls: imageUrls,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: imageUrls.length > 1
            ? _PageIndicator(total: imageUrls.length)
            : null,
        centerTitle: true,
      ),
      body: imageUrls.isEmpty
          ? const Center(
              child: Text('No images', style: TextStyle(color: Colors.white54)),
            )
          : _ImagePageView(imageUrls: imageUrls, initialIndex: initialIndex),
    );
  }
}

class _ImagePageView extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;
  const _ImagePageView(
      {required this.imageUrls, required this.initialIndex});

  @override
  State<_ImagePageView> createState() => _ImagePageViewState();
}

class _ImagePageViewState extends State<_ImagePageView> {
  late PageController _controller;
  late int _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: widget.imageUrls.length,
          onPageChanged: (i) => setState(() => _current = i),
          itemBuilder: (_, i) => _ZoomableImage(url: widget.imageUrls[i]),
        ),
        // Page dots
        if (widget.imageUrls.length > 1)
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.imageUrls.length, (i) {
                final active = i == _current;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 18 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _ZoomableImage extends StatelessWidget {
  final String url;
  const _ZoomableImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 5.0,
      child: Center(
        child: Image.network(
          url,
          fit: BoxFit.contain,
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded /
                        progress.expectedTotalBytes!
                    : null,
                color: Colors.white,
              ),
            );
          },
          errorBuilder: (_, __, ___) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.broken_image_outlined,
                  color: Colors.white38, size: 64),
              const SizedBox(height: 12),
              Text(
                'Could not load image',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int total;
  const _PageIndicator({required this.total});

  @override
  Widget build(BuildContext context) => Text(
        'Photos ($total)',
        style: const TextStyle(color: Colors.white, fontSize: 14),
      );
}