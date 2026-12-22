/// Platform-neutral contracts for NOVA's independently animated 2D rig modules.
///
/// A renderer (Live2D, Rive, or a sprite-based adapter) consumes these values.
/// Hair and outfit are independent modules: they receive body motion as input,
/// but keep their own parameters and secondary-motion state.
enum NovaRigModuleKind { body, face, hair, outfit, accessory }

enum NovaRigMotionSource { head, neck, torso, shoulderLeft, shoulderRight, pelvis }

class NovaRigPose {
  const NovaRigPose({
    this.headYaw = 0,
    this.headPitch = 0,
    this.headRoll = 0,
    this.torsoYaw = 0,
    this.torsoLean = 0,
    this.leftShoulder = 0,
    this.rightShoulder = 0,
    this.pelvisYaw = 0,
    this.motionIntensity = 1,
  });

  final double headYaw;
  final double headPitch;
  final double headRoll;
  final double torsoYaw;
  final double torsoLean;
  final double leftShoulder;
  final double rightShoulder;
  final double pelvisYaw;
  final double motionIntensity;
}

class NovaRigBinding {
  const NovaRigBinding({
    required this.source,
    this.positionWeight = 1,
    this.rotationWeight = 1,
    this.secondaryMotion = true,
  });

  final NovaRigMotionSource source;
  final double positionWeight;
  final double rotationWeight;
  final bool secondaryMotion;
}

class NovaRigModuleFrame {
  const NovaRigModuleFrame({
    required this.kind,
    required this.anchorYaw,
    required this.anchorPitch,
    required this.anchorRoll,
    required this.followWeight,
    required this.motionIntensity,
    required this.secondaryMotionEnabled,
  });

  final NovaRigModuleKind kind;
  final double anchorYaw;
  final double anchorPitch;
  final double anchorRoll;
  final double followWeight;
  final double motionIntensity;
  final bool secondaryMotionEnabled;
}

/// Coordinates independent modules without merging their skeletons.
/// Physics and drawing are supplied by a renderer adapter.
class NovaModularRigCoordinator {
  NovaModularRigCoordinator({
    Map<NovaRigModuleKind, NovaRigBinding>? bindings,
  }) : _bindings = Map.unmodifiable(bindings ?? _defaultBindings);

  static const Map<NovaRigModuleKind, NovaRigBinding> _defaultBindings = {
    NovaRigModuleKind.body: NovaRigBinding(
      source: NovaRigMotionSource.torso,
      secondaryMotion: false,
    ),
    NovaRigModuleKind.face: NovaRigBinding(
      source: NovaRigMotionSource.head,
      secondaryMotion: false,
    ),
    NovaRigModuleKind.hair: NovaRigBinding(
      source: NovaRigMotionSource.head,
      positionWeight: 0.85,
      rotationWeight: 0.9,
    ),
    NovaRigModuleKind.outfit: NovaRigBinding(
      source: NovaRigMotionSource.torso,
      positionWeight: 0.9,
      rotationWeight: 0.8,
    ),
    NovaRigModuleKind.accessory: NovaRigBinding(
      source: NovaRigMotionSource.head,
      positionWeight: 0.8,
      rotationWeight: 0.85,
    ),
  };

  final Map<NovaRigModuleKind, NovaRigBinding> _bindings;
  Map<NovaRigModuleKind, NovaRigBinding> get bindings => _bindings;

  NovaRigModuleFrame frameFor(NovaRigModuleKind kind, NovaRigPose pose) {
    final binding = _bindings[kind];
    if (binding == null) {
      throw ArgumentError.value(kind, 'kind', 'No rig binding configured');
    }

    final sourceAngles = switch (binding.source) {
      NovaRigMotionSource.head => (pose.headYaw, pose.headPitch, pose.headRoll),
      NovaRigMotionSource.neck => (pose.headYaw, pose.headPitch, pose.headRoll),
      NovaRigMotionSource.torso => (pose.torsoYaw, pose.torsoLean, 0.0),
      NovaRigMotionSource.shoulderLeft => (pose.leftShoulder, 0.0, 0.0),
      NovaRigMotionSource.shoulderRight => (pose.rightShoulder, 0.0, 0.0),
      NovaRigMotionSource.pelvis => (pose.pelvisYaw, 0.0, 0.0),
    };

    return NovaRigModuleFrame(
      kind: kind,
      anchorYaw: sourceAngles.$1 * binding.rotationWeight,
      anchorPitch: sourceAngles.$2 * binding.rotationWeight,
      anchorRoll: sourceAngles.$3 * binding.rotationWeight,
      followWeight: binding.positionWeight,
      motionIntensity: pose.motionIntensity,
      secondaryMotionEnabled: binding.secondaryMotion,
    );
  }
}
