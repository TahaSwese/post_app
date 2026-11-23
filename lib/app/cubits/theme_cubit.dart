import 'dart:developer';
import 'dart:ui' show PlatformDispatcher;
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/secure_store.dart';

class ThemeState extends Equatable {
  final ThemeMode? preferred;

  const ThemeState({this.preferred});

  bool get followsDevice => preferred == null;

  Brightness get brightness => switch (preferred) {
        ThemeMode.dark => Brightness.dark,
        ThemeMode.light => Brightness.light,
        _ => PlatformDispatcher.instance.platformBrightness,
      };

  bool get isDark => brightness == Brightness.dark;

  @override
  List<Object?> get props => [preferred];
}

class ThemeCubit extends Cubit<ThemeState> {
  static const _storageKey = 'preferred_theme';

  ThemeCubit() : super(const ThemeState()) {
    loadSavedTheme();
  }

  Future<void> loadSavedTheme() async {
    try {
      final saved = await appSecureStorage.read(key: _storageKey);
      if (isClosed || saved == null) return;
      final mode = switch (saved) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => null,
      };
      if (mode != null) {
        AppColors.applyBrightness(mode == ThemeMode.dark ? Brightness.dark : Brightness.light);
        emit(ThemeState(preferred: mode));
      }
    } catch (e, st) {
      log('Failed to load saved theme: $e', stackTrace: st);
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (isClosed) return;
    AppColors.applyBrightness(mode == ThemeMode.dark ? Brightness.dark : Brightness.light);
    emit(ThemeState(preferred: mode));

    try {
      await appSecureStorage.write(
        key: _storageKey,
        value: mode == ThemeMode.dark ? 'dark' : 'light',
      );
    } catch (e, st) {
      log('Failed to save theme: $e', stackTrace: st);
    }
  }

  Future<void> followDevice() async {
    if (isClosed) return;
    AppColors.applyBrightness(PlatformDispatcher.instance.platformBrightness);
    emit(const ThemeState());

    try {
      await appSecureStorage.delete(key: _storageKey);
    } catch (e, st) {
      log('Failed to clear saved theme: $e', stackTrace: st);
    }
  }

  Future<void> toggleTheme() => setMode(state.isDark ? ThemeMode.light : ThemeMode.dark);
}