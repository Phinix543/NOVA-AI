import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/core/intelligence/nova_ai_contracts.dart';
import 'package:nova_ai/core/intelligence/nova_openrouter_provider.dart';

void main() {
  test('OpenRouter provider exposes the selected free Nemotron model', () {
    final provider = AurevaOpenRouterProvider();
    addTearDown(provider.close);

    expect(provider.kind, AurevaAiProviderKind.cloud);
    expect(
      provider.model,
      'nvidia/nemotron-3-ultra-550b-a55b:free',
    );
    expect(provider.supports(AurevaAiTask.conversation), isTrue);
    expect(provider.supports(AurevaAiTask.complexReasoning), isTrue);
    expect(provider.supports(AurevaAiTask.summarization), isTrue);
    expect(provider.supports(AurevaAiTask.deviceAction), isFalse);
    expect(provider.supports(AurevaAiTask.imageUnderstanding), isFalse);
  });
}
