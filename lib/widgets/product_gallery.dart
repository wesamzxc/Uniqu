import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/appearance.dart';
import '../models/market_listing.dart';

ImageProvider productImage(String source) {
  if (source.startsWith('assets/')) return AssetImage(source);
  if (source.startsWith('https://') || source.startsWith('http://')) {
    return CachedNetworkImageProvider(source);
  }
  if (kIsWeb) return NetworkImage(source);
  return FileImage(File(source));
}

class ProductPhoto extends StatelessWidget {
  const ProductPhoto(
    this.listing, {
    super.key,
    this.index = 0,
    this.fit = BoxFit.cover,
    this.fullscreen = false,
    this.cacheWidth,
    this.cacheHeight,
  });
  final MarketListing listing;
  final int index;
  final BoxFit fit;
  final bool fullscreen;
  final int? cacheWidth;
  final int? cacheHeight;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Icon(
        listing.placeholder,
        size: 44,
        color: fullscreen ? Colors.white70 : context.colors.primary,
      ),
    );
    return ColoredBox(
      color: fullscreen ? Colors.black : context.colors.surface,
      child: listing.imageUrls.isEmpty
          ? fallback
          : Image(
              image: ResizeImage.resizeIfNeeded(
                cacheWidth,
                cacheHeight,
                productImage(listing.imageUrls[index]),
              ),
              fit: fit,
              semanticLabel: '${listing.title}، صورة ${index + 1}',
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

class ProductGallery extends StatefulWidget {
  const ProductGallery(this.listing, {super.key});
  final MarketListing listing;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  final pages = PageController();
  int selected = 0;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void select(int index) {
    if (pages.hasClients) pages.jumpToPage(index);
    setState(() => selected = index);
  }

  Future<void> expand() async {
    var current = selected;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) =>
            _PhotoViewer(widget.listing, current, (index) => current = index),
      ),
    );
    if (mounted && current != selected) select(current);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.listing;
    final count = item.imageUrls.length;
    if (count == 1) {
      // Let a single portrait or landscape photo keep its native aspect ratio.
      return GestureDetector(
        onTap: expand,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: double.infinity,
            minHeight: 180,
            maxHeight: (MediaQuery.sizeOf(context).width * 1.8).clamp(
              260.0,
              900.0,
            ),
          ),
          child: ProductPhoto(item),
        ),
      );
    }
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: (MediaQuery.sizeOf(context).width * 1.05).clamp(270.0, 500.0),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (count == 0)
                ProductPhoto(item)
              else
                GestureDetector(
                  onTap: expand,
                  child: PageView.builder(
                    controller: pages,
                    itemCount: count,
                    onPageChanged: (index) => setState(() => selected = index),
                    itemBuilder: (_, index) =>
                        ProductPhoto(item, index: index, fit: BoxFit.contain),
                  ),
                ),
              if (count > 1)
                Positioned(
                  left: 14,
                  bottom: 12,
                  child: IgnorePointer(child: _Counter(selected, count)),
                ),
            ],
          ),
        ),
        if (count > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: SizedBox(
              height: 62,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: count,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => Semantics(
                  key: ValueKey('thumbnail-$index'),
                  button: true,
                  selected: index == selected,
                  label: 'عرض الصورة ${index + 1}',
                  child: GestureDetector(
                    onTap: () => select(index),
                    child: Container(
                      width: 62,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          width: 2,
                          color: selected == index
                              ? context.colors.primary
                              : context.colors.outline,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: ProductPhoto(item, index: index),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter(this.index, this.total);
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: Text(
        '${index + 1} / $total',
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          fontFeatures: [FontFeature.tabularFigures()],
          color: Colors.white,
        ),
      ),
    ),
  );
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer(this.listing, this.start, this.onChanged);
  final MarketListing listing;
  final int start;
  final ValueChanged<int> onChanged;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final pages = PageController(initialPage: widget.start);
  late int selected = widget.start;
  bool zoomed = false;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.listing.imageUrls.length;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: PageView.builder(
                  controller: pages,
                  physics: zoomed ? const NeverScrollableScrollPhysics() : null,
                  onPageChanged: (index) {
                    setState(() => selected = index);
                    widget.onChanged(index);
                  },
                  itemCount: count,
                  itemBuilder: (_, index) => _ZoomPhoto(
                    listing: widget.listing,
                    index: index,
                    onZoom: (value) {
                      if (index == selected && zoomed != value) {
                        setState(() => zoomed = value);
                      }
                    },
                  ),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: SafeArea(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'إغلاق الصور',
                        color: Colors.white,
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                      if (count > 1) _Counter(selected, count),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomPhoto extends StatefulWidget {
  const _ZoomPhoto({
    required this.listing,
    required this.index,
    required this.onZoom,
  });
  final MarketListing listing;
  final int index;
  final ValueChanged<bool> onZoom;

  @override
  State<_ZoomPhoto> createState() => _ZoomPhotoState();
}

class _ZoomPhotoState extends State<_ZoomPhoto> {
  final transform = TransformationController();

  @override
  void dispose() {
    transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onDoubleTap: () {
      transform.value = Matrix4.identity();
      widget.onZoom(false);
    },
    child: InteractiveViewer(
      transformationController: transform,
      maxScale: 5,
      onInteractionUpdate: (_) =>
          widget.onZoom(transform.value.getMaxScaleOnAxis() > 1.001),
      onInteractionEnd: (_) =>
          widget.onZoom(transform.value.getMaxScaleOnAxis() > 1.001),
      child: ProductPhoto(
        widget.listing,
        index: widget.index,
        fullscreen: true,
        fit: BoxFit.contain,
      ),
    ),
  );
}
