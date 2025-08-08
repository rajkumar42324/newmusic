import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:hive/hive.dart';

class FolderScannerService {
  Future<void> scanFoldersForMusic() async {
    // Request permissions
    if (Platform.isAndroid) {
      final status = await Permission.mediaLibrary.request();
      if (!status.isGranted) {
        // Handle the case where the user denies the permission
        return;
      }
    } else if (Platform.isIOS) {
      final status = await Permission.photos.request();
      if (!status.isGranted) {
         // Handle the case where the user denies the permission
        print('Photo library permission denied');
      }
    }

    // Use file_picker to get directory paths
    final String? selectedDirectory = await FilePicker.platform.getDirectoryPath(
      lockParentWindow: true, // Consider platform specifics
    );

    if (selectedDirectory == null) {
      // User cancelled the picker
      return;
    }

    final musicFiles = <String>[];
    final directory = Directory(selectedDirectory);

    await _scanDirectory(directory, musicFiles);

    // Store file paths in Hive box
    final allSongsBox = await Hive.openBox<String>('all_songs');
    await allSongsBox.addAll(musicFiles);
  }

  Future<void> _scanDirectory(Directory directory, List<String> musicFiles) async {
    try {
      await for (final entity in directory.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          final fileExtension = entity.path.split('.').last.toLowerCase();
          if (fileExtension == 'mp3' || fileExtension == 'wav') {
            // FilePicker.platform.getDirectoryPath does not have allowCompression
            // The file reading itself handles the content, no need to specify allowCompression here
            musicFiles.add(entity.path);
          }
        }
      }
    } catch (e) {
      // Handle errors during scanning
    }
  }
}