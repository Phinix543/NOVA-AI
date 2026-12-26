import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/core/intelligence/nova_ai_contracts.dart';
import 'package:nova_ai/core/intelligence/nova_intelligence_service.dart';

class FakeProvider implements AurevaAiProvider {
  FakeProvider(this.kind, {this.available = true});
  @override
  final AurevaAiProviderKind kind;
  final bool available;

  @override
  bool supports(AurevaAiTask task) => true;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<AurevaAiResponse> generate(AurevaAiRequest request) async =>
      AurevaAiResponse(text: 'ok', provider: kind, modelName: 'fake');
}

void main() {
  test('simple tasks prefer local AI', () async {
    final service = AurevaIntelligenceService(providers: [
      FakeProvider(AurevaAiProviderKind.cloud),
      FakeProvider(AurevaAiProviderKind.local),
    ]);
    final result = await service.respond(
      const AurevaAiRequest(task: AurevaAiTask.conversation, prompt: 'Halo'),
    );
    expect(result.provider, AurevaAiProviderKind.local);
  });

  test('complex reasoning prefers cloud AI', () async {
    final service = AurevaIntelligenceService(providers: [
      FakeProvider(AurevaAiProviderKind.local),
      FakeProvider(AurevaAiProviderKind.cloud),
    ]);
    final result = await service.respond(
      const AurevaAiRequest(
        task: AurevaAiTask.complexReasoning,
        prompt: 'Analisis mendalam',
        allowCloudProcessing: true,
      ),
    );
    expect(result.provider, AurevaAiProviderKind.cloud);
  });

  test('private data stays local unless cloud is explicitly allowed', () async {
    final service = AurevaIntelligenceService(providers: [
      FakeProvider(AurevaAiProviderKind.cloud),
      FakeProvider(AurevaAiProviderKind.local),
    ]);
    final result = await service.respond(
      const AurevaAiRequest(
        task: AurevaAiTask.conversation,
        prompt: 'Data pribadi',
        containsPrivateData: true,
      ),
    );
    expect(result.provider, AurevaAiProviderKind.local);
  });

  test('device actions require user approval', () async {
    final service = AurevaIntelligenceService(providers: [
      FakeProvider(AurevaAiProviderKind.local),
    ]);
    expect(
      () => service.respond(const AurevaAiRequest(
        task: AurevaAiTask.deviceAction,
        prompt: 'Ubah pengaturan',
      )),
      throwsA(isA<AurevaAiRoutingException>()),
    );
  });

  test('local provider is used when offline is required', () async {
    final service = AurevaIntelligenceService(providers: [
      FakeProvider(AurevaAiProviderKind.cloud),
      FakeProvider(AurevaAiProviderKind.local),
    ]);
    final result = await service.respond(const AurevaAiRequest(
      task: AurevaAiTask.conversation,
      prompt: 'Tetap offline',
      requiresOffline: true,
    ));
    expect(result.provider, AurevaAiProviderKind.local);
  });
}
