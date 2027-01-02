/// AUREVA cognition foundation.
///
/// This module models a stable assistant identity, explicit user-approved
/// memory, reflection notes, and plans that require approval before actions.
/// It does not claim or implement subjective consciousness.
enum AurevaMemoryCategory { preference, project, instruction, context }

class AurevaIdentity {
  const AurevaIdentity({
    this.name = 'AUREVA',
    this.role = 'AI companion and digital assistant',
    this.principles = const [
      'Be honest about capabilities and uncertainty',
      'Protect user privacy and request consent',
      'Explain plans before taking consequential actions',
      'Keep simulated emotions distinct from real experience',
    ],
  });

  final String name;
  final String role;
  final List<String> principles;
}

class AurevaMemoryEntry {
  const AurevaMemoryEntry({
    required this.id,
    required this.category,
    required this.content,
    required this.createdAt,
    this.userApproved = false,
  });

  final String id;
  final AurevaMemoryCategory category;
  final String content;
  final DateTime createdAt;
  final bool userApproved;

  AurevaMemoryEntry approve() => AurevaMemoryEntry(
        id: id,
        category: category,
        content: content,
        createdAt: createdAt,
        userApproved: true,
      );
}

class AurevaPlan {
  const AurevaPlan({
    required this.goal,
    required this.steps,
    this.requiresUserApproval = true,
  });

  final String goal;
  final List<String> steps;
  final bool requiresUserApproval;
}

/// Safe first-stage cognition coordinator. Memory is in-memory only for now;
/// persistence and model integration must be added and tested separately.
class AurevaCognition {
  AurevaCognition({AurevaIdentity? identity})
      : identity = identity ?? const AurevaIdentity();

  final AurevaIdentity identity;
  final List<AurevaMemoryEntry> _memories = [];
  final List<String> _reflectionNotes = [];

  List<AurevaMemoryEntry> get memories => List.unmodifiable(_memories);
  List<String> get reflectionNotes => List.unmodifiable(_reflectionNotes);

  void proposeMemory(AurevaMemoryEntry entry) {
    if (_memories.any((item) => item.id == entry.id)) return;
    _memories.add(entry);
  }

  bool approveMemory(String id) {
    final index = _memories.indexWhere((item) => item.id == id);
    if (index < 0) return false;
    _memories[index] = _memories[index].approve();
    return true;
  }

  bool forgetMemory(String id) {
    final index = _memories.indexWhere((item) => item.id == id);
    if (index < 0) return false;
    _memories.removeAt(index);
    return true;
  }

  void addReflection(String note) {
    final normalized = note.trim();
    if (normalized.isNotEmpty) _reflectionNotes.add(normalized);
  }

  AurevaPlan createPlan(String goal, {List<String> knownSteps = const []}) {
    final cleanGoal = goal.trim();
    if (cleanGoal.isEmpty) {
      throw ArgumentError.value(goal, 'goal', 'Goal must not be empty.');
    }
    final steps = knownSteps
        .map((step) => step.trim())
        .where((step) => step.isNotEmpty)
        .toList(growable: false);
    return AurevaPlan(
      goal: cleanGoal,
      steps: steps.isEmpty
          ? [
              'Clarify the desired outcome',
              'Prepare a proposed approach',
              'Show the plan and wait for user approval',
            ]
          : [...steps, 'Show the plan and wait for user approval'],
    );
  }

  /// Returns only user-approved memories, never unapproved suggestions.
  List<AurevaMemoryEntry> approvedMemories() =>
      List.unmodifiable(_memories.where((item) => item.userApproved));
}
