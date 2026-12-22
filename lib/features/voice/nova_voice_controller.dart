import 'dart:async';

/// Voice states shared by the NOVA UI and 2D character runtime.
enum NovaVoiceState { idle, preparing, speaking, paused, failed }

/// Playback events must reflect real provider/player state, never intended state.
class NovaVoiceEvent {
  const NovaVoiceEvent(this.state, {this.message});
  final NovaVoiceState state;
  final String? message;
}

/// Provider-neutral contract. A concrete cloud or on-device provider can be
/// connected later without coupling the UI to a vendor SDK.
abstract interface class NovaSpeechProvider {
  Future<void> speak(
    String text, {
    required String languageCode,
    required double rate,
    required String style,
  });

  Future<void> stop();

  Stream<NovaVoiceEvent> get events;
}

/// Owns NOVA's voice playback lifecycle and exposes honest state to the UI.
class NovaVoiceController {
  NovaVoiceController(this.provider);

  final NovaSpeechProvider provider;
  NovaVoiceState state = NovaVoiceState.idle;
  String? lastError;
  StreamSubscription<NovaVoiceEvent>? _subscription;

  void listen(void Function() onChanged) {
    _subscription ??= provider.events.listen((event) {
      state = event.state;
      lastError = event.message;
      onChanged();
    });
  }

  Future<void> speak(String text) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;
    state = NovaVoiceState.preparing;
    lastError = null;
    try {
      await provider.speak(
        cleanText,
        languageCode: 'id-ID',
        rate: 1.0,
        style: 'cute_warm_cheerful_natural',
      );
    } catch (error) {
      state = NovaVoiceState.failed;
      lastError = 'Voice playback is unavailable.';
      rethrow;
    }
  }

  Future<void> stop() async {
    await provider.stop();
    state = NovaVoiceState.idle;
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    await provider.stop();
  }
}
