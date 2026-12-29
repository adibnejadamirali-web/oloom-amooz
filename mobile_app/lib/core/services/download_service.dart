import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../models/settings_models.dart';

class DownloadService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(minutes: 5),
    ),
  );

  Future<Directory> _getDownloadsDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/oloom_downloads');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<DownloadItem> downloadFile({
    required String id,
    required String title,
    required String type,
    required String url,
    required String extension,
    void Function(double progress)? onProgress,
  }) async {
    final dir = await _getDownloadsDir();
    final safeId = id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final filePath = '${dir.path}/$safeId.$extension';

    await _dio.download(
      url,
      filePath,
      onReceiveProgress: (received, total) {
        if (total > 0 && onProgress != null) {
          onProgress(received / total);
        }
      },
    );

    final file = File(filePath);
    final size = await file.length();
    return DownloadItem(
      id: id,
      title: title,
      type: type,
      localPath: filePath,
      sizeBytes: size,
      downloadedAt: DateTime.now(),
    );
  }

  Future<bool> existsLocal(String path) async {
    if (path.isEmpty) return false;
    return File(path).exists();
  }

  Future<void> deleteLocal(String path) async {
    final f = File(path);
    if (await f.exists()) {
      await f.delete();
    }
  }

  Future<int> totalCacheBytes() async {
    try {
      final dir = await getTemporaryDirectory();
      return _dirSize(dir);
    } catch (_) {
      return 0;
    }
  }

  Future<void> clearTempCache() async {
    try {
      final dir = await getTemporaryDirectory();
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          await entity.delete(recursive: true);
        }
      }
    } catch (_) {}
  }

  Future<int> _dirSize(Directory dir) async {
    int total = 0;
    if (!await dir.exists()) return 0;
    await for (final e in dir.list(recursive: true, followLinks: false)) {
      if (e is File) {
        total += await e.length();
      }
    }
    return total;
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
