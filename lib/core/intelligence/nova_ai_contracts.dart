enum AurevaAiProviderKind { cloud, local }

enum AurevaAiTask {
  conversation,
  complexReasoning,
  summarization,
  imageUnderstanding,
  deviceAction,
}

enum AurevaAiMode { automatic, cloudOnly, localOnly }

class AurevaAiRequest {
  const AurevaAiRequest({
    required this.task,
    required this.prompt,
    this.containsPrivateData = false,
    this.allowCloudProcessing = false,
    this.requiresOffline = false,
    this.actionApproved = false,
  });

  final AurevaAiTask task;
  final String prompt;
  final bool containsPrivateData;
  final bool allowCloudProcessing;
  final bool requiresOffline;
  final bool actionApproved;
}

class AurevaAiResponse {
  const AurevaAiResponse({
    required this.text,
    required this.provider,
    this.modelName = 'unknown',
  });

  final String text;
  final AurevaAiProviderKind provider;
  final String modelName;
}

abstract interface class AurevaAiProvider {
  AurevaAiProviderKind get kind;
  bool supports(AurevaAiTask task);
  Future<bool> isAvailable();
  Future<AurevaAiResponse> generate(AurevaAiRequest request);
}

class AurevaAiRoutingException implements Exception {
  const AurevaAiRoutingException(this.message);
  final String message;

  @override
  String toString() => 'AurevaAiRoutingException: $message';
}
