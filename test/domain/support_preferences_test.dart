import 'package:desvape/features/profile/domain/support_preferences.dart';
import 'package:test/test.dart';

void main() {
  test('reasons are optional, trimmed and support two or more entries', () {
    expect(
      SupportPreferences.cleanReasons(['  Meu tempo  ', '', 'Mais controle']),
      ['Meu tempo', 'Mais controle'],
    );
    expect(SupportPreferences.cleanReasons([]), isEmpty);
  });
  test(
    'bounded input rejects long, excessive and control-character reasons',
    () {
      for (final values in [
        List.filled(9, 'motivo'),
        ['x' * 121],
        ['linha\nquebrada'],
      ]) {
        expect(
          () => SupportPreferences.cleanReasons(values),
          throwsArgumentError,
        );
      }
    },
  );
}
