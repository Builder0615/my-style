import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/inspiration_repository.dart';

class LocalInspirationRepository implements InspirationRepository {
  LocalInspirationRepository(this._preferences, this._logger);

  static const _snapshotKey = 'inspiration.daily_snapshot.v1';

  final SharedPreferences _preferences;
  final Logger _logger;

  @override
  Future<DailyInspirationSnapshot?> loadForDay(DateTime day) async {
    final snapshot = _readSnapshot();
    if (snapshot == null || snapshot.dayKey != _dayKey(day)) return null;
    if (snapshot.looks.length != 3) return null;

    final folder = await _inspirationFolder();
    for (final look in snapshot.looks) {
      if (!_isOwnedPath(look.path, folder.path) ||
          !await File(look.path).exists()) {
        return null;
      }
    }
    return snapshot;
  }

  @override
  Future<Uint8List> readLook(InspirationLook look) async {
    final folder = await _inspirationFolder();
    if (!_isOwnedPath(look.path, folder.path)) {
      throw const FileSystemException(
        'Inspiration path is outside app storage.',
      );
    }
    return File(look.path).readAsBytes();
  }

  @override
  Future<void> saveForDay(
    DateTime day,
    List<InspirationLookContent> contents,
  ) async {
    if (contents.length != 3) {
      throw ArgumentError.value(
        contents.length,
        'contents',
        'Expected 3 looks.',
      );
    }

    final folder = await _inspirationFolder();
    final previous = _readSnapshot();
    final createdPaths = <String>[];
    var committed = false;
    try {
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final looks = <InspirationLook>[];
      for (var index = 0; index < contents.length; index++) {
        final content = contents[index];
        final extension = _extensionFor(content.mimeType);
        final path = '${folder.path}/look-$stamp-$index.$extension';
        await File(path).writeAsBytes(content.bytes, flush: true);
        createdPaths.add(path);
        looks.add(
          InspirationLook(
            path: path,
            mimeType: content.mimeType,
            referenceAssetIds: content.referenceAssetIds,
          ),
        );
      }

      final snapshot = DailyInspirationSnapshot(
        dayKey: _dayKey(day),
        generatedAt: DateTime.now(),
        looks: looks,
      );
      final saved = await _preferences.setString(
        _snapshotKey,
        jsonEncode(snapshot.toJson()),
      );
      if (!saved) {
        throw const FileSystemException('Could not persist inspiration index.');
      }
      committed = true;

      try {
        await _deleteSnapshotFiles(previous, folder.path);
      } catch (error) {
        _logger.w(
          () =>
              '[LocalInspirationRepository] Previous snapshot cleanup failed error=${error.runtimeType}',
        );
      }
      _logger.i(
        () => '[LocalInspirationRepository] Daily inspiration saved looks=3',
      );
    } catch (error) {
      if (!committed) {
        for (final path in createdPaths) {
          await _deleteOwnedFile(path, folder.path);
        }
      }
      _logger.e(
        () =>
            '[LocalInspirationRepository] Daily inspiration save failed error=${error.runtimeType}',
      );
      rethrow;
    }
  }

  DailyInspirationSnapshot? _readSnapshot() {
    final raw = _preferences.getString(_snapshotKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return DailyInspirationSnapshot.fromJson(
        jsonDecode(raw) as Map<String, Object?>,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<Directory> _inspirationFolder() async {
    final root = await getApplicationDocumentsDirectory();
    final folder = Directory('${root.path}/my-style/inspiration');
    await folder.create(recursive: true);
    return folder;
  }

  String _dayKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  String _extensionFor(String mimeType) => switch (mimeType) {
    'image/jpeg' => 'jpg',
    'image/webp' => 'webp',
    'image/gif' => 'gif',
    _ => 'png',
  };

  bool _isOwnedPath(String path, String folderPath) =>
      path.startsWith('$folderPath${Platform.pathSeparator}') &&
      !path.contains('..');

  Future<void> _deleteSnapshotFiles(
    DailyInspirationSnapshot? snapshot,
    String folderPath,
  ) async {
    if (snapshot == null) return;
    for (final look in snapshot.looks) {
      await _deleteOwnedFile(look.path, folderPath);
    }
  }

  Future<void> _deleteOwnedFile(String path, String folderPath) async {
    if (!_isOwnedPath(path, folderPath)) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
