import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  automatic(null),
  brazilianPortuguese(Locale('pt', 'BR')),
  english(Locale('en'));

  const AppLanguage(this.locale);
  final Locale? locale;

  static AppLanguage fromStored(String? value) => switch (value) {
    'pt-BR' => brazilianPortuguese,
    'en' => english,
    _ => automatic,
  };
}

Locale resolveAppLocale(Iterable<Locale> deviceLocales) {
  for (final locale in deviceLocales) {
    if (locale.languageCode == 'en') return const Locale('en');
    if (locale.languageCode == 'pt') return const Locale('pt', 'BR');
  }
  return const Locale('pt', 'BR');
}

const _languageKey = 'desvape.app-language';
final appPreferencesProvider = Provider<SharedPreferences?>((ref) => null);
final appLanguageProvider =
    NotifierProvider<AppLanguageController, AppLanguage>(
      AppLanguageController.new,
    );

class AppLanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguage.fromStored(
    ref.watch(appPreferencesProvider)?.getString(_languageKey),
  );

  Future<void> select(AppLanguage preference) async {
    if (state == preference) return;
    state = preference;
    await ref
        .read(appPreferencesProvider)
        ?.setString(_languageKey, preference.locale?.toLanguageTag() ?? 'auto');
  }
}

final deviceLocalesProvider = NotifierProvider<DeviceLocales, List<Locale>>(
  DeviceLocales.new,
);

class DeviceLocales extends Notifier<List<Locale>> {
  @override
  List<Locale> build() => WidgetsBinding.instance.platformDispatcher.locales;

  void update(List<Locale>? locales) => state = locales ?? const [];
}

final appLocaleProvider = Provider<Locale>((ref) {
  return ref.watch(appLanguageProvider).locale ??
      resolveAppLocale(ref.watch(deviceLocalesProvider));
});
