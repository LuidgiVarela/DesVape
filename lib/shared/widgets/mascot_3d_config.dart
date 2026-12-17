/// Export a self-contained glTF 2.0 GLB with these animation clip names.
abstract final class Mascot3dConfig {
  static const model = 'assets/mascot3d/companion.glb';
  static const viewer = 'assets/mascot3d/viewer.html';
  static const idleClip = 'Idle';
  static const positiveClip = 'Positive';
  static const attentionClip = 'Attention';
  static const loadTimeout = Duration(seconds: 12);
  // Cold WKWebView startup delayed page navigation by over 60 seconds in QA.
  static const iosLoadTimeout = Duration(seconds: 90);
}
