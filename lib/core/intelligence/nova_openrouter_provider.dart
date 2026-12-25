import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'nova_ai_contracts.dart';
import '../personality/nova_personality.dart';

/// OpenRouter-backed cloud provider. The API key is stored in the platform's
/// secure credential store and is never written into source code or prefs.
class AurevaOpenRouterProvider implements AurevaAiProvider {
  AurevaOpenRouterProvider({
    FlutterSecureStorage? secureStorage,
    HttpClient? httpClient,
    this.model = defaultModel,
  })  : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _httpClient = httpClient ?? HttpClient();

  static const String defaultModel =
      'nvidia/nemotron-3-ultra-550b-a55b:free';
  static const String apiKeyStorageKey = 'nova.openrouter.api_key.v1';

  final FlutterSecureStorage _secureStorage;
  final HttpClient _httpClient;
  final String model;

  @override
  AurevaAiProviderKind get kind => AurevaAiProviderKind.cloud;

  Future<void> saveApiKey(String apiKey) async {
    final normalized = apiKey.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(apiKey, 'apiKey', 'API key cannot be empty.');
    }
    await _secureStorage.write(key: apiKeyStorageKey, value: normalized);
  }

  Future<void> clearApiKey() =>
      _secureStorage.delete(key: apiKeyStorageKey);

  Future<bool> hasApiKey() async {
    final value = await _secureStorage.read(key: apiKeyStorageKey);
    return value != null && value.trim().isNotEmpty;
  }

  @override
  bool supports(AurevaAiTask task) => task == AurevaAiTask.conversation ||
      task == AurevaAiTask.complexReasoning ||
      task == AurevaAiTask.summarization;

  @override
  Future<bool> isAvailable() => hasApiKey();

  @override
  Future<AurevaAiResponse> generate(AurevaAiRequest request) async {
    if (!supports(request.task)) {
      throw const AurevaAiRoutingException(
        'OpenRouter provider tidak mendukung jenis tugas ini.',
      );
    }
    if (request.containsPrivateData && !request.allowCloudProcessing) {
      throw const AurevaAiRoutingException(
        'Data pribadi tidak dikirim ke layanan cloud tanpa persetujuan.',
      );
    }

    final apiKey = await _secureStorage.read(key: apiKeyStorageKey);
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw const AurevaAiRoutingException(
        'API key OpenRouter belum diatur. Buka Pengaturan > AI Provider.',
      );
    }

    final uri = Uri.https('openrouter.ai', '/api/v1/chat/completions');
    final httpRequest = await _httpClient.postUrl(uri).timeout(
          const Duration(seconds: 20),
        );
    httpRequest.headers
      ..set(HttpHeaders.authorizationHeader, 'Bearer ${apiKey.trim()}')
      ..set(HttpHeaders.contentTypeHeader, 'application/json')
      ..set('X-Title', 'AUREVA AI');

    httpRequest.write(jsonEncode({
      'model': model,
      'messages': [
        {'role': 'system', 'content': AurevaPersonality.systemPrompt},
        {'role': 'user', 'content': request.prompt},
      ],
      'temperature': 0.7,
    }));

    final response = await httpRequest.close().timeout(
          const Duration(seconds: 90),
        );
    final responseBody = await utf8.decoder.bind(response).join();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String detail = 'HTTP ${response.statusCode}';
      try {
        final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
        final error = decoded['error'];
        if (error is Map && error['message'] is String) {
          detail = error['message'] as String;
        }
      } catch (_) {
        // Keep the status-only message if the provider response is not JSON.
      }
      throw AurevaAiRoutingException('OpenRouter gagal: $detail');
    }

    final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const AurevaAiRoutingException(
        'OpenRouter tidak mengembalikan jawaban.',
      );
    }
    final message = (choices.first as Map)['message'];
    final content = message is Map ? message['content'] : null;
    if (content is! String || content.trim().isEmpty) {
      throw const AurevaAiRoutingException(
        'Jawaban AI kosong atau memiliki format yang tidak didukung.',
      );
    }

    return AurevaAiResponse(
      text: content.trim(),
      provider: AurevaAiProviderKind.cloud,
      modelName: model,
    );
  }

  void close() => _httpClient.close(force: true);
}
