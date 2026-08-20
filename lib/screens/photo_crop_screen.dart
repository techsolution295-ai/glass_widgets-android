import 'dart:io';

import 'package:flutter/material.dart';

import '../services/local_media_store.dart';
import '../ui/gallery/gallery_theme.dart';

class PhotoCropScreen extends StatefulWidget {
  const PhotoCropScreen({super.key, required this.path});

  final String path;

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  final _boundary = GlobalKey();
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final bytes = await LocalMediaStore.capturePng(_boundary, pixelRatio: 2.2);
      if (bytes == null) {
        if (mounted) Navigator.pop(context, widget.path);
        return;
      }
      final path = await LocalMediaStore.persistBytes(bytes);
      if (!mounted) return;
      Navigator.pop(context, path ?? widget.path);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111118),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111118),
        foregroundColor: Colors.white,
        title: const Text('Crop photo'),
        actions: [
          TextButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Saving…' : 'Use', style: const TextStyle(color: GalleryColors.accent, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Text(
              'Pinch to zoom and drag to frame the photo. The square is what the widget will show.',
              style: TextStyle(color: Color(0xFFB8B8C4), height: 1.4),
            ),
          ),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white24),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: RepaintBoundary(
                        key: _boundary,
                        child: InteractiveViewer(
                          minScale: 1,
                          maxScale: 4,
                          child: Image.file(File(widget.path), fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: FilledButton(
                onPressed: _busy ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: GalleryColors.accent,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Use cropped photo', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
