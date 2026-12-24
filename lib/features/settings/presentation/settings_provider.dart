import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  const SettingsState({
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.calmReadingMode = false,
    this.tableMode = false,
    this.adultConfirmed = false,
    this.swipeHintDismissed = false,
    this.loaded = false,
  });

  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool calmReadingMode;
  final bool tableMode;
  final bool adultConfirmed;
  final bool swipeHintDismissed;
  final bool loaded;

  SettingsState copyWith({
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? calmReadingMode,
    bool? tableMode,
    bool? adultConfirmed,
    bool? swipeHintDismissed,
    bool? loaded,
  }) {
    return SettingsState(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      calmReadingMode: calmReadingMode ?? this.calmReadingMode,
      tableMode: tableMode ?? this.tableMode,
      adultConfirmed: adultConfirmed ?? this.adultConfirmed,
      swipeHintDismissed: swipeHintDismissed ?? this.swipeHintDismissed,
      loaded: loaded ?? this.loaded,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  static const _soundKey = 'settings_sound_enabled';
  static const _hapticsKey = 'settings_haptics_enabled';
  static const _calmKey = 'settings_calm_reading_mode';
  static const _tableKey = 'settings_table_mode';
  static const _adultKey = 'settings_adult_confirmed';
  static const _hintKey = 'settings_swipe_hint_dismissed';

  @override
  SettingsState build() {
    _loadFromPrefs();
    return const SettingsState();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = state.copyWith(
        soundEnabled: prefs.getBool(_soundKey) ?? true,
        hapticsEnabled: prefs.getBool(_hapticsKey) ?? true,
        calmReadingMode: prefs.getBool(_calmKey) ?? false,
        tableMode: prefs.getBool(_tableKey) ?? false,
        adultConfirmed: prefs.getBool(_adultKey) ?? false,
        swipeHintDismissed: prefs.getBool(_hintKey) ?? false,
        loaded: true,
      );
    } catch (_) {
      state = state.copyWith(loaded: true);
    }
  }

  Future<void> _saveBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (_) {
      // Mantiene estado en memoria si el almacenamiento local no está disponible.
    }
  }

  Future<void> setSoundEnabled(bool value) async {
    state = state.copyWith(soundEnabled: value);
    await _saveBool(_soundKey, value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    state = state.copyWith(hapticsEnabled: value);
    await _saveBool(_hapticsKey, value);
  }

  Future<void> setCalmReadingMode(bool value) async {
    state = state.copyWith(calmReadingMode: value);
    await _saveBool(_calmKey, value);
  }

  Future<void> setTableMode(bool value) async {
    state = state.copyWith(tableMode: value);
    await _saveBool(_tableKey, value);
  }

  Future<void> setAdultConfirmed(bool value) async {
    state = state.copyWith(adultConfirmed: value);
    await _saveBool(_adultKey, value);
  }

  Future<void> dismissSwipeHint() async {
    if (state.swipeHintDismissed) return;
    state = state.copyWith(swipeHintDismissed: true);
    await _saveBool(_hintKey, true);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
