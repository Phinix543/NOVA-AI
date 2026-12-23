import 'nova_ai_contracts.dart';

class NovaIntelligenceService {
  NovaIntelligenceService({
    required this.providers,
    this.mode = NovaAiMode.automatic,
  });

  final List<NovaAiProvider> providers;
  NovaAiMode mode;

  Future<NovaAiResponse> respond(NovaAiRequest request) async {
    if (request.task == NovaAiTask.deviceAction && !request.actionApproved) {
      throw const NovaAiRoutingException(
        'Tindakan perangkat memerlukan persetujuan pengguna.',
      );
    }

    final candidates = _orderedCandidates(request);
    Object? lastError;

    for (final provider in candidates) {
      try {
        if (!provider.supports(request.task)) continue;
        if (!await provider.isAvailable()) continue;
        return await provider.generate(request);
      } catch (error) {
        lastError = error;
      }
    }

    if (lastError != null) {
      throw NovaAiRoutingException('Semua provider gagal: $lastError');
    }
    throw const NovaAiRoutingException(
      'Tidak ada provider AI yang tersedia untuk tugas ini.',
    );
  }

  List<NovaAiProvider> _orderedCandidates(NovaAiRequest request) {
    final eligible = providers.where((provider) {
      if (mode == NovaAiMode.cloudOnly &&
          provider.kind != NovaAiProviderKind.cloud) return false;
      if (mode == NovaAiMode.localOnly &&
          provider.kind != NovaAiProviderKind.local) return false;
      if (request.requiresOffline &&
          provider.kind != NovaAiProviderKind.local) return false;
      if (request.containsPrivateData &&
          !request.allowCloudProcessing &&
          provider.kind != NovaAiProviderKind.local) return false;
      if (provider.kind == NovaAiProviderKind.cloud &&
          !request.allowCloudProcessing &&
          request.containsPrivateData) return false;
      return true;
    }).toList();

    if (mode != NovaAiMode.automatic) return eligible;

    // Prefer local for quick/basic tasks and cloud for complex reasoning.
    if (request.task == NovaAiTask.complexReasoning ||
        request.task == NovaAiTask.imageUnderstanding) {
      eligible.sort((a, b) =>
          _priority(b.kind).compareTo(_priority(a.kind)));
    } else {
      eligible.sort((a, b) =>
          _priority(a.kind).compareTo(_priority(b.kind)));
    }
    return eligible;
  }

  int _priority(NovaAiProviderKind kind) =>
      kind == NovaAiProviderKind.local ? 0 : 1;
}
