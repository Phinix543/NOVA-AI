/// Named states used by NOVA's 2D companion renderer.
enum NovaCharacterState {
  idle,
  greeting,
  listening,
  thinking,
  speaking,
  happy,
  confused,
  surprised,
  touchReaction,
  hidden,
}

/// Small platform-neutral state model. Rendering/rig playback is supplied by
/// the final layered character asset and platform renderer.
class NovaCharacterController {
  NovaCharacterState _state = NovaCharacterState.idle;
  NovaCharacterState get state => _state;

  bool get mouthShouldAnimate => _state == NovaCharacterState.speaking;
  bool get isVisible => _state != NovaCharacterState.hidden;

  void setListening(bool active) {
    if (_state == NovaCharacterState.hidden) return;
    _state = active ? NovaCharacterState.listening : NovaCharacterState.idle;
  }

  void setThinking(bool active) {
    if (_state == NovaCharacterState.hidden) return;
    _state = active ? NovaCharacterState.thinking : NovaCharacterState.idle;
  }

  /// Call only while real audio playback is active.
  void setSpeaking(bool active) {
    if (_state == NovaCharacterState.hidden) return;
    _state = active ? NovaCharacterState.speaking : NovaCharacterState.idle;
  }

  void react(NovaCharacterState reaction) {
    if (_state == NovaCharacterState.hidden) return;
    const allowed = {
      NovaCharacterState.greeting,
      NovaCharacterState.happy,
      NovaCharacterState.confused,
      NovaCharacterState.surprised,
      NovaCharacterState.touchReaction,
    };
    if (allowed.contains(reaction)) _state = reaction;
  }

  void hide() => _state = NovaCharacterState.hidden;
  void show() => _state = NovaCharacterState.idle;
  void reset() => _state = NovaCharacterState.idle;
}
