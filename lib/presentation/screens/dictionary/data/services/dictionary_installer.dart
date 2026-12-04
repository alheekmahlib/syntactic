import 'dart:developer';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:nahawi/core/utils/constants/extensions/download_extension.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../dictionary_config.dart';

/// Finds, downloads and unpacks dictionary.db in the app documents folder.
/// The download goes through the app's own DownloadExtension/ApiClient, so
/// the GitLab fallback URL is used automatically where GitHub is blocked.
class DictionaryInstaller {
  Future<String> dbPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, DictionaryConfig.dbFileName);
  }

  Future<String> chatsPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, DictionaryConfig.chatsFileName);
  }

  Future<bool> isInstalled() async => File(await dbPath()).exists();

  /// Downloads the zip (GitHub first, GitLab fallback), unpacks it,
  /// deletes the zip. [onProgress] receives 0.0 to 1.0 while downloading.
  Future<void> install({required void Function(double) onProgress}) async {
    final dir = await getApplicationDocumentsDirectory();
    final zipPath = p.join(dir.path, '${DictionaryConfig.dbFileName}.zip');
    try {
      // DownloadExtension checks connectivity first; its error snackbar keys
      // (downloadError/fileDownloaded) have no translations, so both messages
      // are suppressed here and the install view shows the retry state.
      final downloaded = await downloadFile(
        url: DictionaryConfig.dbDownloadUrl,
        savePath: zipPath,
        fallbackUrl: DictionaryConfig.dbDownloadFallbackUrl.isEmpty
            ? null
            : DictionaryConfig.dbDownloadFallbackUrl,
        showSuccessMessage: false,
        onReceiveProgress: (received, total) {
          if (total > 0) onProgress(received / total);
        },
        onError: (e) => log('Dictionary download failed: $e',
            name: 'DictionaryInstaller'),
      );
      if (!downloaded) {
        throw const FileSystemException('dictionary download failed');
      }
      await extractFileToDisk(zipPath, dir.path);
    } finally {
      final zip = File(zipPath);
      if (await zip.exists()) await zip.delete();
    }
    if (!await isInstalled()) {
      throw const FileSystemException('dictionary.db missing after unzip');
    }
  }

  Future<void> remove() async {
    final file = File(await dbPath());
    if (await file.exists()) await file.delete();
  }
}
