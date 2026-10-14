import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:desvape/shared/widgets/mascot_3d_config.dart';

void main() {
  test('GLB is local, self-contained, volumetric and has required animation channels', () {
    final bytes = File(Mascot3dConfig.model).readAsBytesSync();
    final header = ByteData.sublistView(bytes);
    expect(header.getUint32(0, Endian.little), 0x46546c67);
    expect(header.getUint32(4, Endian.little), 2);
    expect(header.getUint32(8, Endian.little), bytes.length);
    final jsonLength = header.getUint32(12, Endian.little);
    final gltf = jsonDecode(
      utf8.decode(bytes.sublist(20, 20 + jsonLength)),
    ) as Map<String, dynamic>;
    expect(gltf['asset']['version'], '2.0');
    expect(gltf['buffers'].single['uri'], isNull);
    expect(gltf['images'], isNull);
    final clips = (gltf['animations'] as List).cast<Map<String, dynamic>>();
    expect(
      clips.map((c) => c['name']),
      containsAll([
        Mascot3dConfig.idleClip,
        Mascot3dConfig.positiveClip,
        Mascot3dConfig.attentionClip,
      ]),
    );
    final idle = clips.firstWhere((c) => c['name'] == Mascot3dConfig.idleClip);
    final nodes = gltf['nodes'] as List;
    final targets = (idle['channels'] as List)
        .map((c) => nodes[c['target']['node'] as int]['name'])
        .toSet();
    expect(
      targets,
      containsAll([
        'Body',
        'Head',
        'EyeLeft',
        'EyeRight',
        'ArmLeft',
        'ArmRight',
      ]),
    );
    expect(bytes.length, lessThan(500000));
  });
  test(
    'viewer bundles dependencies offline and forbids external connections',
    () {
      final html = File(Mascot3dConfig.viewer).readAsStringSync();
      expect(html, contains("connect-src 'none'"));
      expect(html, isNot(contains('https://')));
      expect(File('assets/mascot3d/viewer.bundle.js').existsSync(), isTrue);
      expect(
        File('assets/mascot3d/vendor/LICENSE-three.txt').readAsStringSync(),
        contains('MIT'),
      );
    },
  );
}
