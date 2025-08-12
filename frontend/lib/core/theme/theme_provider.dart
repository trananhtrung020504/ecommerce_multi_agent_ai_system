import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';





class ThemeModeState {
  final ThemeMode themeMode;

  ThemeModeState({required this.themeMode});

  ThemeModeState copyWith({ThemeMode? themeMode}) {
    return ThemeModeState(themeMode: themeMode ?? this.themeMode);
  }
}

class ThemeModeNotifier extends Notifier<ThemeModeState> {
  @override
  ThemeModeState build() {
    return ThemeModeState(themeMode: ThemeMode.dark);
  }

  void toggleTheme() {
    state = state.copyWith(
      themeMode: state.themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark,
    );
  }
}

final ThemeModeNotifierProvider = NotifierProvider<ThemeModeNotifier,ThemeModeState>(ThemeModeNotifier.new);
