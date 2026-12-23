import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/core/intelligence/nova_ai_contracts.dart';
import 'package:nova_ai/core/intelligence/nova_intelligence_service.dart';

class FakeProvider implements NovaAiProvider {
  FakeProvider(this.kind, {this.available = true});
  @override
  final NovaAiProviderKind kind;
  final bool available;

  @override
  bool supports(NovaAiTask task) => true;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<NovaAiResponse> generate(NovaAiRequest request) async =>
      NovaAiResponse(text: 'ok', provider: kind, modelName: 'fake');
}

void main() {
  test('simple tasks prefer local AI', () async {
    final service = NovaIntelligenceService(providers: [
      FakeProvider(NovaAiProviderKind.cloud),
      FakeProvider(NovaAiProviderKind.local),
    ]);
    final result = await service.respond(
      const NovaAiRequest(task: NovaAiTask.conversation, prompt: 'Halo'),
    );
    expect(result.provider, NovaAiProviderKind.local);
  });

  test('complex reasoning prefers cloud AI', () async {
    final service = NovaIntelligenceService(providers: [
      FakeProvider(NovaAiProviderKind.local),
      FakeProvider(NovaAiProviderKind.cloud),
    ]);
    final result = await service.respond(
      const NovaAiRequest(
        task: NovaAiTask.complexReasoning,
        prompt: 'Analisis mendalam',
        allowCloudProcessing: true,
      ),
    );
    expect(result.provider, NovaAiProviderKind.cloud);
  });

  test('private data stays local unless cloud is explicitly allowed', () async {
    final service = NovaIntelligenceService(providers: [
      FakeProvider(NovaAiProviderKind.cloud),
      FakeProvider(NovaAiProviderKind.local),
    ]);
    final result = await service.respond(
      const NovaAiRequest(
        task: NovaAiTask.conversation,
        prompt: 'Data pribadi',
        containsPrivateData: true,
      ),
    );
    expect(result.provider, NovaAiProviderKind.local);
  });

  test('device actions require user approval', () async {
    final service = NovaIntelligenceService(providers: [
      FakeProvider(NovaAiProviderKind.local),
    ]);
    expect(
      () => service.respond(const NovaAiRequest(
        task: NovaAiTask.deviceAction,
        prompt: 'Ubah pengaturan',
      )),
      throwsA(isA<NovaAiRoutingException>()),
    );
  });

  test('local provider is used when offline is required', () async {
    final service = NovaIntelligenceService(providers: [
      FakeProvider(NovaAiProviderKind.cloud),
      FakeProvider(NovaAiProviderKind.local),
    ]);
    final result = await service.respond(const NovaAiRequest(
      task: NovaAiTask.conversation,
      prompt: 'Tetap offline',
      requiresOffline: true,
    ));
    expect(result.provider, NovaAiProviderKind.local);
  });
}
