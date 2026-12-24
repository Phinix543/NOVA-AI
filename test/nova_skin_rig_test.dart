import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/widgets/nova_character.dart';

void main() {
  test('every NOVA outfit has a distinct rig profile', () {
    final profiles = NovaSkin.values.map((skin) => skin.outfitRig).toList();
    final ids = profiles.map((profile) => profile.id).toSet();

    expect(ids.length, NovaSkin.values.length);
    expect(profiles.every((profile) => profile.bones.contains('root')), isTrue);
    expect(profiles.every((profile) => profile.bones.contains('spine')), isTrue);
  });

  test('all eight skins have unique display labels', () {
    expect(NovaSkin.values.length, 8);
    expect(NovaSkin.values.map((skin) => skin.label).toSet().length, 8);
  });
}
