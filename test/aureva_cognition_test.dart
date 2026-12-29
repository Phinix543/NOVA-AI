import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/services/aureva_cognition.dart';

void main() {
  group('AurevaCognition', () {
    test('only exposes memories after explicit approval', () {
      final cognition = AurevaCognition();
      cognition.proposeMemory(AurevaMemoryEntry(
        id: 'pref-1',
        category: AurevaMemoryCategory.preference,
        content: 'Use Indonesian',
        createdAt: DateTime.utc(2026, 12, 30),
      ));

      expect(cognition.approvedMemories(), isEmpty);
      expect(cognition.approveMemory('pref-1'), isTrue);
      expect(cognition.approvedMemories(), hasLength(1));
      expect(cognition.approvedMemories().single.userApproved, isTrue);
    });

    test('allows a memory to be forgotten', () {
      final cognition = AurevaCognition();
      cognition.proposeMemory(AurevaMemoryEntry(
        id: 'project-1',
        category: AurevaMemoryCategory.project,
        content: 'AUREVA',
        createdAt: DateTime.utc(2026, 12, 30),
      ));

      expect(cognition.forgetMemory('project-1'), isTrue);
      expect(cognition.memories, isEmpty);
      expect(cognition.forgetMemory('project-1'), isFalse);
    });

    test('creates plans that require user approval', () {
      final plan = AurevaCognition().createPlan(
        'Improve the assistant',
        knownSteps: ['Review current capabilities', 'Propose changes'],
      );

      expect(plan.goal, 'Improve the assistant');
      expect(plan.requiresUserApproval, isTrue);
      expect(plan.steps.last, contains('user approval'));
    });

    test('rejects an empty goal', () {
      expect(() => AurevaCognition().createPlan('  '), throwsArgumentError);
    });
  });
}
