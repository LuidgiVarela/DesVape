enum SupportActivity {
  breathing(60),
  puzzle(120),
  fitting(60);

  const SupportActivity(this.seconds);
  final int seconds;

  int elapsed(DateTime start, DateTime now) =>
      now.difference(start).inSeconds.clamp(0, seconds);

  bool ready(int elapsed, {bool puzzleSolved = false}) => this == fitting
      ? puzzleSolved
      : elapsed >= seconds || (this == puzzle && puzzleSolved);
}
