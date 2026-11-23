import 'package:flutter/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

extension LocalizationExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

class L10n {
  static AppLocalizations? _current;

  static AppLocalizations get current =>
      _current ?? lookupAppLocalizations(const Locale('ar'));

  static void update(AppLocalizations localizations) {
    _current = localizations;
  }
}
