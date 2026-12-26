import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/widgets/nova_character.dart';

void main() {
  test('every AUREVA outfit has a distinct rig profile', () {
    final profiles = AurevaSkin.values.map((skin) => skin.outfitRig).toList();
    final ids = profiles.map((profile) => profile.id).toSet();

    expect(ids.length, AurevaSkin.values.length);
    expect(profiles.every((profile) => profile.bones.contains('root')), isTrue);
    expect(profiles.every((profile) => profile.bones.contains('spine')), isTrue);
  });

  test('all eight skins have unique display labels', () {
    expect(AurevaSkin.values.length, 8);
    expect(AurevaSkin.values.map((skin) => skin.label).toSet().length, 8);
  });
}
