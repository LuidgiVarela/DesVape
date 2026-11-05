/// Remote failure never erases the local journey. Retrying local cleanup does
/// not repeat the remote deletion (whose access token may no longer be valid).
class DeleteAccount {
  DeleteAccount({
    required this.remote,
    required this.local,
    required this.signOut,
  });
  final Future<void> Function() remote, local, signOut;
  bool _remoteDeleted = false;
  bool get remoteDeleted => _remoteDeleted;
  bool _localDeleted = false;
  Future<void>? _running;
  Future<void> execute({required bool confirmed}) {
    if (!confirmed) return Future.error(ArgumentError('Confirmation required'));
    return _running ??= _execute();
  }

  Future<void> _execute() async {
    try {
      if (!_remoteDeleted) {
        await remote();
        _remoteDeleted = true;
      }
      if (!_localDeleted) {
        await local();
        _localDeleted = true;
      }
      await signOut();
    } finally {
      _running = null;
    }
  }
}
