enum NovaAiProviderKind { cloud, local }

enum NovaAiTask {
  conversation,
  complexReasoning,
  summarization,
  imageUnderstanding,
  deviceAction,
}

enum NovaAiMode { automatic, cloudOnly, localOnly }

class NovaAiRequest {
  const NovaAiRequest({
    required this.task,
    required this.prompt,
    this.containsPrivateData = false,
    this.allowCloudProcessing = false,
    this.requiresOffline = false,
    this.actionApproved = false,
  });

  final NovaAiTask task;
  final String prompt;
  final bool containsPrivateData;
  final bool allowCloudProcessing;
  final bool requiresOffline;
  final bool actionApproved;
}

class NovaAiResponse {
  const NovaAiResponse({
    required this.text,
    required this.provider,
    this.modelName = 'unknown',
  });

  final String text;
  final NovaAiProviderKind provider;
  final String modelName;
}

abstract interface class NovaAiProvider {
  NovaAiProviderKind get kind;
  bool supports(NovaAiTask task);
  Future<bool> isAvailable();
  Future<NovaAiResponse> generate(NovaAiRequest request);
}

class NovaAiRoutingException implements Exception {
  const NovaAiRoutingException(this.message);
  final String message;

  @override
  String toString() => 'NovaAiRoutingException: $message';
}
