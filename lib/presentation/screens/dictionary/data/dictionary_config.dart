/// Settings for the dictionary tab. Nothing secret lives here.
class DictionaryConfig {
  DictionaryConfig._();

  /// URL of the deployed Cloudflare Worker (see worker/README_AR.md).
  /// While it still contains YOUR-SUBDOMAIN the app skips the AI step and
  /// uses the offline search only.
  static const String workerUrl =
      'https://syntactic-dictionary-keywords.haozo89.workers.dev';

  /// Where the app downloads the zipped database (made by build_db.py).
  /// Example: a GitHub release asset of the syntactic repo.
  static const String dbDownloadUrl =
      'https://github.com/alheekmahlib/Islamic_database/releases/download/dictionary_db/dictionary.db.zip';
  static const String dbDownloadFallbackUrl =
      'https://gitlab.com/haozo89/islamic_database/-/raw/main/dictionary/dictionary.db.zip?inline=false';

  static const String dbFileName = 'dictionary.db';
  static const String chatsFileName = 'dictionary_chats.db';

  static const Duration workerTimeout = Duration(seconds: 8);
  static const int maxResults = 12;
  static const int perTermResults = 4;

  static bool get workerConfigured => !workerUrl.contains('YOUR-SUBDOMAIN');
}
