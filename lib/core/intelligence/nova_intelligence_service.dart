import 'nova_ai_contracts.dart';

class AurevaIntelligenceService {
  AurevaIntelligenceService({
    required this.providers,
    this.mode = AurevaAiMode.automatic,
  });

  final List<AurevaAiProvider> providers;
  AurevaAiMode mode;

  Future<AurevaAiResponse> respond(AurevaAiRequest request) async {
    if (request.task == AurevaAiTask.deviceAction && !request.actionApproved) {
      throw const AurevaAiRoutingException(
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
      throw AurevaAiRoutingException('Semua provider gagal: $lastError');
    }
    throw const AurevaAiRoutingException(
      'Tidak ada provider AI yang tersedia untuk tugas ini.',
    );
  }

  List<AurevaAiProvider> _orderedCandidates(AurevaAiRequest request) {
    final eligible = providers.where((provider) {
      if (mode == AurevaAiMode.cloudOnly &&
          provider.kind != AurevaAiProviderKind.cloud) return false;
      if (mode == AurevaAiMode.localOnly &&
          provider.kind != AurevaAiProviderKind.local) return false;
      if (request.requiresOffline &&
          provider.kind != AurevaAiProviderKind.local) return false;
      if (request.containsPrivateData &&
          !request.allowCloudProcessing &&
          provider.kind != AurevaAiProviderKind.local) return false;
      if (provider.kind == AurevaAiProviderKind.cloud &&
          !request.allowCloudProcessing &&
          request.containsPrivateData) return false;
      return true;
    }).toList();

    if (mode != AurevaAiMode.automatic) return eligible;

    // Prefer local for quick/basic tasks and cloud for complex reasoning.
    if (request.task == AurevaAiTask.complexReasoning ||
        request.task == AurevaAiTask.imageUnderstanding) {
      eligible.sort((a, b) =>
          _priority(b.kind).compareTo(_priority(a.kind)));
    } else {
      eligible.sort((a, b) =>
          _priority(a.kind).compareTo(_priority(b.kind)));
    }
    return eligible;
  }

  int _priority(AurevaAiProviderKind kind) =>
      kind == AurevaAiProviderKind.local ? 0 : 1;
}
