/// Export a self-contained glTF 2.0 GLB with these animation clip names.
abstract final class Mascot3dConfig {
  static const model = 'assets/mascot3d/companion.glb';
  static const viewer = 'assets/mascot3d/viewer.html';
  static const idleClip = 'Idle';
  static const positiveClip = 'Positive';
  static const attentionClip = 'Attention';
  static const loadTimeout = Duration(seconds: 12);
}
