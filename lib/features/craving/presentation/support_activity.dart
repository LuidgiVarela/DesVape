enum SupportActivity {
  breathing(60),
  puzzle(120),
  fitting(120);

  const SupportActivity(this.seconds);
  final int seconds;

  int elapsed(DateTime start, DateTime now) =>
      now.difference(start).inSeconds.clamp(0, seconds);

  bool ready(int elapsed, {bool puzzleSolved = false}) =>
      elapsed >= seconds || (this != breathing && puzzleSolved);
}
