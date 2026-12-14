import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'service_providers.dart';

/// Holds app appearance, language, and optional AI configuration.
class SettingsState {
  final bool isDarkMode;
  final bool isArabic;
  final String geminiApiKey;

  const SettingsState({
    required this.isDarkMode,
    required this.isArabic,
    required this.geminiApiKey,
  });

  SettingsState copyWith({
    bool? isDarkMode,
    bool? isArabic,
    String? geminiApiKey,
  }) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isArabic: isArabic ?? this.isArabic,
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
    );
  }
}

/// Persists theme, language, and Gemini key in [SharedPreferences].
class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final storage = ref.read(storageServiceProvider);
    return SettingsState(
      isDarkMode: storage.isDarkMode,
      isArabic: storage.isArabic,
      geminiApiKey: storage.geminiApiKey,
    );
  }

  Future<void> toggleDarkMode(bool value) async {
    await ref.read(storageServiceProvider).setDarkMode(value);
    state = state.copyWith(isDarkMode: value);
  }

  Future<void> toggleArabic(bool value) async {
    await ref.read(storageServiceProvider).setArabic(value);
    state = state.copyWith(isArabic: value);
  }

  Future<void> saveGeminiApiKey(String key) async {
    final trimmed = key.trim();
    await ref.read(storageServiceProvider).setGeminiApiKey(trimmed);
    state = state.copyWith(geminiApiKey: trimmed);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
