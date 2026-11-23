import 'dart:developer';
import 'dart:ui' show PlatformDispatcher;
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/resources/l10n.dart';
import '../../core/utils/secure_store.dart';
import '../../l10n/gen/app_localizations.dart';

class LocaleState extends Equatable {
  final Locale? preferred;

  const LocaleState({this.preferred});

  bool get followsDevice => preferred == null;

  Locale get resolved => preferred ?? LocaleCubit.deviceLocale();

  @override
  List<Object?> get props => [preferred];
}

class LocaleCubit extends Cubit<LocaleState> {
  static const _storageKey = 'preferred_locale';
  static const arabic = Locale('ar');
  static const english = Locale('en');

  LocaleCubit() : super(const LocaleState()) {
    loadSavedLocale();
  }

  static Locale deviceLocale() {
    for (final locale in PlatformDispatcher.instance.locales) {
      if (locale.languageCode == 'en') return english;
      if (locale.languageCode == 'ar') return arabic;
    }
    return const Locale('ar');
  }

  Future<void> loadSavedLocale() async {
    try {
      final saved = await appSecureStorage.read(key: _storageKey);
      if (saved != null && saved.isNotEmpty) {
        final loc = Locale(saved);
        final locData = await AppLocalizations.delegate.load(loc);
        L10n.update(locData);
        if (isClosed) return;
        emit(LocaleState(preferred: loc));
      }
    } catch (e, st) {
      log('Failed to load saved locale: $e', stackTrace: st);
    }
  }

  Future<void> setLocale(Locale locale) async {
    try {
      await appSecureStorage.write(key: _storageKey, value: locale.languageCode);
    } catch (e, st) {
      log('Failed to save locale: $e', stackTrace: st);
    }
    final locData = await AppLocalizations.delegate.load(locale);
    L10n.update(locData);
    if (isClosed) return;
    emit(LocaleState(preferred: locale));
  }

  Future<void> toggleLocale() =>
      setLocale(state.resolved.languageCode == 'ar' ? english : arabic);
}