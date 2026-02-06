import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../../../data/models/book_model.dart';

class FileScannerService {
  // Lists of folder names to skip (system folders or inaccessible ones)
  final List<String> _excludedFolders = [
    'Android', // System data
    'data', // Restricted app data
    'obb', // Game files
    'lost+found',
    '.thumbnails',
  ];

  Future<List<BookModel>> scanDeviceForPdfs() async {
    List<BookModel> foundBooks = [];

    // On Android, this is the standard path for internal storage root
    Directory rootDir = Directory('/storage/emulated/0');

    if (!await rootDir.exists()) {
      // Fallback: This is the method that was giving you the error
      // It returns a list, so we take the first one and go up to the root
      final directories = await getExternalStorageDirectories(
        type: StorageDirectory.documents,
      );
      if (directories != null && directories.isNotEmpty) {
        // Navigate up to find the actual root if possible
        rootDir = Directory(directories.first.path.split('/Android')[0]);
      }
    }

    await _searchDirectory(rootDir, foundBooks);
    return foundBooks;
  }

  Future<void> _searchDirectory(
    Directory dir,
    List<BookModel> foundBooks,
  ) async {
    try {
      // 2. List all entities in the directory (files and folders)
      final List<FileSystemEntity> entities = dir.listSync(
        recursive: false,
        followLinks: false,
      );

      for (var entity in entities) {
        String name = entity.path.split('/').last;

        // Check if it's a directory and NOT in the excluded list
        if (entity is Directory &&
            !_excludedFolders.contains(name) &&
            !name.startsWith('.')) {
          await _searchDirectory(entity, foundBooks);
        }
        // Check if it's a PDF file
        else if (entity is File && entity.path.toLowerCase().endsWith('.pdf')) {
          foundBooks.add(
            BookModel(
              id: entity.path, // Use path as unique ID
              title: name,
              path: entity.path,
            ),
          );
        }
      }
    } catch (e) {
      // Access denied to this specific folder, skip it silently
      // This handles folders we don't have permission to read
      print("Access denied for folder: ${dir.path}");
    }
  }
}
