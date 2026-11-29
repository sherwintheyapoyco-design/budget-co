import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The phone's small key-value store. Set in main() (and in tests).
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider is set in main()'),
);

/// English, Filipino, or Taglish (its own translation file, en_PH).
enum AppLanguage {
  english('en', 'English'),
  filipino('fil', 'Filipino'),
  taglish('taglish', 'Taglish');

  const AppLanguage(this.code, this.label);

  /// Saved on the phone.
  final String code;

  /// Always shown in its own name, whatever language the app is in.
  final String label;

  Locale get locale => switch (this) {
        AppLanguage.english => const Locale('en'),
        AppLanguage.filipino => const Locale('fil'),
        AppLanguage.taglish => const Locale('en', 'PH'),
      };

  static AppLanguage fromCode(String? code) =>
      values.firstWhere((v) => v.code == code, orElse: () => AppLanguage.english);
}

/// How the Money Coach talks. The numbers never change, only the wording.
enum CoachStyle {
  barkada,
  friendly,
  serious;

  static CoachStyle fromName(String? name) =>
      values.firstWhere((v) => v.name == name, orElse: () => CoachStyle.friendly);
}

@immutable
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.english,
    this.coach = CoachStyle.friendly,
    this.onboarded = false,
  });

  final AppLanguage language;
  final CoachStyle coach;

  /// True once the person finished the first screens ("Try muna").
  final bool onboarded;

  AppSettings copyWith({AppLanguage? language, CoachStyle? coach, bool? onboarded}) => AppSettings(
        language: language ?? this.language,
        coach: coach ?? this.coach,
        onboarded: onboarded ?? this.onboarded,
      );
}

class SettingsController extends Notifier<AppSettings> {
  static const _kLanguage = 'settings.language';
  static const _kCoach = 'settings.coach';
  static const _kOnboarded = 'settings.onboarded';

  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final p = ref.watch(sharedPrefsProvider);
    return AppSettings(
      language: AppLanguage.fromCode(p.getString(_kLanguage)),
      coach: CoachStyle.fromName(p.getString(_kCoach)),
      onboarded: p.getBool(_kOnboarded) ?? false,
    );
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);
    await _prefs.setString(_kLanguage, language.code);
  }

  Future<void> setCoach(CoachStyle coach) async {
    state = state.copyWith(coach: coach);
    await _prefs.setString(_kCoach, coach.name);
  }

  Future<void> finishOnboarding() async {
    state = state.copyWith(onboarded: true);
    await _prefs.setBool(_kOnboarded, true);
  }

  /// "Start over": deletes everything this app saved on the phone.
  Future<void> startOver() async {
    await _prefs.clear();
    state = const AppSettings();
  }
}

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
