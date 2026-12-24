import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Persists note media files (images, drawings, audio recordings) in app storage.
class NoteMediaService {
  NoteMediaService._internal();
  static final NoteMediaService _instance = NoteMediaService._internal();
  factory NoteMediaService() => _instance;

  Future<Directory> _mediaDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'note_media'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies a picked image file into durable app storage and returns its path.
  Future<String> saveImageFile(String sourcePath) async {
    final dir = await _mediaDir();
    final ext = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath);
    final target = p.join(
      dir.path,
      'img_${DateTime.now().microsecondsSinceEpoch}$ext',
    );
    await File(sourcePath).copy(target);
    return target;
  }

  /// Saves PNG bytes from the drawing canvas into durable app storage.
  Future<String> saveDrawingBytes(Uint8List pngBytes) async {
    final dir = await _mediaDir();
    final target = p.join(
      dir.path,
      'draw_${DateTime.now().microsecondsSinceEpoch}.png',
    );
    await File(target).writeAsBytes(pngBytes, flush: true);
    return target;
  }

  /// Allocates a new `.m4a` file path for voice recording.
  Future<String> allocateAudioPath() async {
    final dir = await _mediaDir();
    return p.join(dir.path, 'rec_${DateTime.now().microsecondsSinceEpoch}.m4a');
  }

  /// Deletes a local media file if it exists (best-effort).
  Future<void> deleteFileIfExists(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
