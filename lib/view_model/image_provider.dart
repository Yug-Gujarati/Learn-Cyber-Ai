import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:learning_cyber_security/ads/AdsVariable.dart';
import 'package:learning_cyber_security/utils/app_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ImageProviderService extends ChangeNotifier {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Map<String, File> cachedImages = {};
  bool _loading = true;
  String? _error;

  static const String _imagesDownloadedKey = 'images_downloaded';
  static const String _lastCheckKey = 'last_check_timestamp';
  static const String _imageManifestKey = 'image_manifest'; // Store image names and sizes
  static const Duration cacheValidDuration = Duration(days: 7);

  bool get isLoading => _loading;
  String? get error => _error;
  bool get hasImages => cachedImages.isNotEmpty;

  /// Set loading state and notify listeners
  void _setLoading(bool value) {
    if (_loading != value) {
      _loading = value;
      notifyListeners();
    }
  }

  /// Set error state and notify listeners
  void _setError(String? value) {
    _error = value;
    if (value != null) {
      _loading = false;
    }
    notifyListeners();
  }

  /// Get stored manifest of downloaded images
  Future<Map<String, int>> _getStoredManifest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final manifestJson = prefs.getString(_imageManifestKey);
      if (manifestJson != null) {
        final Map<String, dynamic> decoded = json.decode(manifestJson);
        return decoded.map((key, value) => MapEntry(key, value as int));
      }
    } catch (e) {
      showLog("⚠️ Error reading manifest: $e");
    }
    return {};
  }

  /// Save manifest of downloaded images
  Future<void> _saveManifest(Map<String, int> manifest) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final manifestJson = json.encode(manifest);
      await prefs.setString(_imageManifestKey, manifestJson);
      showLog("Saved manifest with ${manifest.length} images");
    } catch (e) {
      showLog("Error saving manifest: $e");
    }
  }

  /// Main function - Smart differential sync
  Future<void> loadImages() async {
    _setLoading(true);
    _error = null;
    showLog("Starting smart image loading process");

    try {
      final dir = await getApplicationDocumentsDirectory();
      final localPath = "${dir.path}/images";
      final localDir = Directory(localPath);

      if (!localDir.existsSync()) {
        localDir.createSync(recursive: true);
        showLog("Created images directory");
      }

      // Load from local cache first (instant UX)
      await _loadLocalImages(localDir);
      final int localImageCount = cachedImages.length;
      showLog("Loaded $localImageCount images from local storage");

      final prefs = await SharedPreferences.getInstance();
      final int? lastCheck = prefs.getInt(_lastCheckKey);

      // Check if cache is still valid
      final bool cacheValid = lastCheck != null &&
          DateTime.now().millisecondsSinceEpoch - lastCheck < cacheValidDuration.inMilliseconds;

      // Get stored manifest
      final storedManifest = await _getStoredManifest();
      showLog("Stored manifest has ${storedManifest.length} images");

      // Quick check: If local count matches expected count and cache is valid, skip Firebase
      if (localImageCount == AdsVariable.cs_image_count &&
          localImageCount > 0 &&
          cacheValid &&
          storedManifest.length == AdsVariable.cs_image_count) {
        showLog("Local cache is complete and valid (${localImageCount}/${AdsVariable.cs_image_count} images)");
        _setLoading(false);
        return;
      }

      // Need to check Firebase for missing/updated images
      showLog("Syncing with Firebase (Local: $localImageCount, Expected: ${AdsVariable.cs_image_count})");

      final ListResult result = await _storage.ref("images/introduction").listAll();
      final firebaseImageCount = result.items.length;
      showLog("Found $firebaseImageCount images in Firebase");

      if (result.items.isEmpty) {
        showLog("No images found in Firebase Storage");
        _setLoading(false);
        return;
      }

      // Update expected count if it differs
      // if (AdsVariable.cs_image_count != firebaseImageCount) {
      //   showLog("Updating expected image count: ${AdsVariable.cs_image_count} → $firebaseImageCount");
      //   AdsVariable.cs_image_count = firebaseImageCount;
      // }

      // Build list of images that need downloading
      final Set<String> imagesToDownload = {};
      final Map<String, FullMetadata> firebaseMetadata = {};

      // Fetch metadata for all Firebase images (lightweight operation)
      for (var item in result.items) {
        try {
          final metadata = await item.getMetadata();
          firebaseMetadata[item.name] = metadata;

          final localFile = File("$localPath/${item.name}");
          final storedSize = storedManifest[item.name];

          // Check if image needs downloading
          bool needsDownload = false;
          String reason = "";

          if (!localFile.existsSync()) {
            needsDownload = true;
            reason = "not found locally";
          } else if (localFile.lengthSync() == 0) {
            needsDownload = true;
            reason = "file is empty";
          } else if (storedSize != null && storedSize != metadata.size) {
            needsDownload = true;
            reason = "size mismatch (local: $storedSize, firebase: ${metadata.size})";
          } else if (storedSize == null) {
            needsDownload = true;
            reason = "not in manifest";
          } else if (localFile.lengthSync() != metadata.size) {
            needsDownload = true;
            reason = "file size mismatch (${localFile.lengthSync()} vs ${metadata.size})";
          }

          if (needsDownload) {
            imagesToDownload.add(item.name);
            showLog("Queued for download: ${item.name} ($reason)");
          }
        } catch (e) {
          showLog("Error checking metadata for ${item.name}: $e");
          imagesToDownload.add(item.name); // Download on error
        }
      }

      // Check for orphaned local files (files that don't exist in Firebase)
      final Set<String> firebaseFileNames = firebaseMetadata.keys.toSet();
      final Set<String> localFileNames = cachedImages.keys.toSet();
      final Set<String> orphanedFiles = localFileNames.difference(firebaseFileNames);

      if (orphanedFiles.isNotEmpty) {
        showLog("Found ${orphanedFiles.length} orphaned local files");
        for (var fileName in orphanedFiles) {
          try {
            final file = cachedImages[fileName];
            if (file != null && file.existsSync()) {
              await file.delete();
              showLog("Deleted orphaned file: $fileName");
            }
            cachedImages.remove(fileName);
            cachedImages.remove(fileName);
            storedManifest.remove(fileName);
          } catch (e) {
            showLog("Error deleting orphaned file $fileName: $e");
          }
        }
        notifyListeners();
      }

      if (imagesToDownload.isEmpty) {
        showLog("All images are up to date!");
        await prefs.setInt(_lastCheckKey, DateTime.now().millisecondsSinceEpoch);
        _setLoading(false);
        return;
      }

      // Download only missing/updated images
      showLog("Downloading ${imagesToDownload.length} missing/updated images...");
      int successCount = 0;
      int failCount = 0;
      final newManifest = Map<String, int>.from(storedManifest);

      for (var fileName in imagesToDownload) {
        final item = result.items.firstWhere((i) => i.name == fileName);
        final localFile = File("$localPath/$fileName");
        final metadata = firebaseMetadata[fileName];

        try {
          final url = await item.getDownloadURL();
          final response = await http.get(Uri.parse(url));

          if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
            await localFile.writeAsBytes(response.bodyBytes);
            cachedImages[fileName] = localFile;
            newManifest[fileName] = metadata?.size ?? response.bodyBytes.length;
            successCount++;

            showLog("Downloaded: $fileName (${response.bodyBytes.length} bytes)");

            // Notify after each successful download for progressive UI update
            notifyListeners();
          } else {
            failCount++;
            showLog("Failed to download $fileName: HTTP ${response.statusCode}");
          }
        } catch (e) {
          failCount++;
          showLog("Error downloading $fileName: $e");
        }
      }

      // Save updated manifest
      await _saveManifest(newManifest);

      showLog("Download complete: $successCount successful, $failCount failed");
      showLog("Total images in cache: ${cachedImages.length}");

      // Mark as complete if all images are now downloaded
      if (cachedImages.length == firebaseImageCount && failCount == 0) {
        await prefs.setBool(_imagesDownloadedKey, true);
        await prefs.setInt(_lastCheckKey, DateTime.now().millisecondsSinceEpoch);
        showLog("All images synced successfully!");
      } else if (failCount > 0) {
        showLog("Sync incomplete: ${cachedImages.length}/${firebaseImageCount} images available");
      }

    } catch (e, stackTrace) {
      showLog("Critical error loading images: $e");
      showLog("Stack trace: $stackTrace");
      _setError("Failed to load images: $e");
    }

    _setLoading(false);
    showLog("Image loading process completed (${cachedImages.length} images in cache)");
  }

  /// Load images from local directory
  Future<void> _loadLocalImages(Directory localDir) async {
    try {
      if (!localDir.existsSync()) {
        showLog("Local directory doesn't exist yet");
        return;
      }

      final files = localDir.listSync();
      int loadedCount = 0;

      for (var file in files) {
        if (file is File && file.lengthSync() > 0) {
          final fileName = file.path.split('/').last;
          cachedImages[fileName] = file;
          loadedCount++;
        }
      }

      if (loadedCount > 0) {
        showLog("Loaded $loadedCount images from local cache");
        // Notify immediately so UI can render available images
        notifyListeners();
      } else {
        showLog("No local images found");
      }
    } catch (e) {
      showLog("Error loading local images: $e");
    }
  }

  /// Get image file by name
  File? getImageFileByName(String fileName) {
    final file = cachedImages[fileName];

    if (file == null) {
      showLog("Image not found in cache: $fileName");
      return null;
    }

    if (!file.existsSync()) {
      showLog("Image file missing from disk: $fileName");
      cachedImages.remove(fileName);
      notifyListeners();
      return null;
    }

    return file;
  }

  /// Force refresh - re-download all images
  Future<void> forceRefresh() async {
    showLog("Force refresh initiated");
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_imagesDownloadedKey);
    await prefs.remove(_lastCheckKey);
    await prefs.remove(_imageManifestKey);
    await loadImages();
  }

  /// Clear cache completely
  Future<void> clearCache() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final localPath = "${dir.path}/images";
      final localDir = Directory(localPath);

      if (localDir.existsSync()) {
        await localDir.delete(recursive: true);
      }

      cachedImages.clear();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_imagesDownloadedKey);
      await prefs.remove(_lastCheckKey);
      await prefs.remove(_imageManifestKey);

      notifyListeners();
      showLog("Cache cleared successfully");
    } catch (e) {
      showLog("Error clearing cache: $e");
    }
  }

  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    return {
      'cached_images': cachedImages.length,
      'expected_images': AdsVariable.cs_image_count,
      'is_complete': cachedImages.length == AdsVariable.cs_image_count,
      'is_loading': _loading,
      'has_error': _error != null,
    };
  }
}