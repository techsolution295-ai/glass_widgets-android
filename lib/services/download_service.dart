import 'dart:typed_data';

import '../models/content_models.dart';
import 'content_repository.dart';
import 'native_bridge.dart';

class DownloadResult {
  const DownloadResult({required this.success, required this.message});
  final bool success;
  final String message;
}

class DownloadService {
  DownloadService(this._repo);

  final ContentRepository _repo;
  final Set<String> _done = {};
  final Set<String> _busy = {};

  bool isBusy(String id) => _busy.contains(id);
  bool alreadySaved(String id) => _done.contains(id);

  Future<DownloadResult> saveItem(
    ContentItem item, {
    void Function(double progress)? onProgress,
  }) async {
    if (item.type == ContentType.icon) {
      return const DownloadResult(
        success: false,
        message: 'Icon packs are applied to home apps, not saved to the gallery.',
      );
    }
    if (_busy.contains(item.id)) {
      return const DownloadResult(success: false, message: 'Already downloading.');
    }
    if (_done.contains(item.id)) {
      return const DownloadResult(success: true, message: 'Already saved.');
    }

    final url = item.fullImage;
    if (url.isEmpty) {
      return const DownloadResult(success: false, message: 'No downloadable image for this item.');
    }

    _busy.add(item.id);
    try {
      onProgress?.call(0.15);
      final bytes = await _repo.downloadWithProgress(url, onProgress: onProgress);
      onProgress?.call(0.85);
      final ok = await NativeBridge.saveWallpaper(bytes, item.title);
      if (ok) {
        _done.add(item.id);
        return const DownloadResult(success: true, message: 'Saved to your gallery.');
      }
      return const DownloadResult(success: false, message: 'Could not save to gallery.');
    } catch (_) {
      return const DownloadResult(success: false, message: 'Download failed. Check your connection.');
    } finally {
      _busy.remove(item.id);
    }
  }

  Future<DownloadResult> setWallpaper(
    ContentItem item, {
    void Function(double progress)? onProgress,
  }) async {
    final url = item.fullImage;
    if (url.isEmpty) {
      return const DownloadResult(success: false, message: 'No wallpaper image.');
    }
    try {
      onProgress?.call(0.2);
      final bytes = await _repo.downloadWithProgress(url, onProgress: onProgress);
      onProgress?.call(0.8);
      final ok = await NativeBridge.setWallpaper(Uint8List.fromList(bytes));
      if (ok) return const DownloadResult(success: true, message: 'Wallpaper applied to your home screen.');
      return const DownloadResult(success: false, message: 'Could not set wallpaper.');
    } catch (_) {
      return const DownloadResult(success: false, message: 'Could not set wallpaper. Try again.');
    }
  }
}
