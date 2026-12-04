import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:nahawi/core/services/internet_connection_controller.dart';
import 'package:nahawi/core/utils/helpers/api_client.dart';

import '../dictionary_config.dart';

/// Asks the Cloudflare Worker to turn a question into roots/keywords.
/// Returns null on any problem (offline, quota, bad answer, not configured);
/// the caller then uses the offline search. The model never writes the answer.
/// Goes through the app's own ApiClient instead of a private Dio instance.
class KeywordService {
  KeywordService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<String>?> extract(String question) async {
    if (!DictionaryConfig.workerConfigured) return null;
    if (!InternetConnectionController.instance.isConnected) return null;
    try {
      final result = await _apiClient.request(
        endpoint: '${DictionaryConfig.workerUrl}/keywords',
        method: HttpMethod.post,
        data: {'q': question},
        // Custom options only to widen the 5s default timeout; the model can
        // be slow on its first request after a cold start.
        options: Options(
          method: 'POST',
          sendTimeout: DictionaryConfig.workerTimeout,
          receiveTimeout: DictionaryConfig.workerTimeout,
        ),
      );
      final List<String>? terms = result.fold(
        (failure) {
          log('Keyword request failed: ${failure.message}',
              name: 'DictionaryKeywords');
          return null;
        },
        (data) {
          if (data is! Map) return null;
          final found = <String>[
            ..._strings(data['roots']),
            ..._strings(data['words']),
          ];
          return found.isEmpty ? null : found;
        },
      );
      return terms;
    } catch (e) {
      log('Keyword service unavailable: $e', name: 'DictionaryKeywords');
      return null;
    }
  }

  List<String> _strings(Object? value) => value is List
      ? value.whereType<String>().where((s) => s.trim().isNotEmpty).toList()
      : const [];
}
