import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/core/intelligence/nova_ai_contracts.dart';
import 'package:nova_ai/core/intelligence/nova_openrouter_provider.dart';

void main() {
  test('OpenRouter provider exposes the selected free Nemotron model', () {
    final provider = NovaOpenRouterProvider();
    addTearDown(provider.close);

    expect(provider.kind, NovaAiProviderKind.cloud);
    expect(
      provider.model,
      'nvidia/nemotron-3-ultra-550b-a55b:free',
    );
    expect(provider.supports(NovaAiTask.conversation), isTrue);
    expect(provider.supports(NovaAiTask.complexReasoning), isTrue);
    expect(provider.supports(NovaAiTask.summarization), isTrue);
    expect(provider.supports(NovaAiTask.deviceAction), isFalse);
    expect(provider.supports(NovaAiTask.imageUnderstanding), isFalse);
  });
}
