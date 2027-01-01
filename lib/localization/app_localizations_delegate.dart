import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Flutter's material and Cupertino catalogs do not necessarily contain every
/// language supported by Afghan Bazar. These delegates keep the app usable for
/// Pashto by falling back to Flutter's English system strings while the app's
/// own strings and text direction remain localized.
class AppMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const AppMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    final delegate = GlobalMaterialLocalizations.delegate;
    return delegate.load(
      delegate.isSupported(locale) ? locale : const Locale('en'),
    );
  }

  @override
  bool shouldReload(covariant AppMaterialLocalizationsDelegate oldDelegate) =>
      false;
}

class AppCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const AppCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    final delegate = GlobalCupertinoLocalizations.delegate;
    return delegate.load(
      delegate.isSupported(locale) ? locale : const Locale('en'),
    );
  }

  @override
  bool shouldReload(
    covariant AppCupertinoLocalizationsDelegate oldDelegate,
  ) =>
      false;
}

class AppWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const AppWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) {
    final delegate = GlobalWidgetsLocalizations.delegate;
    return delegate.load(
      delegate.isSupported(locale) ? locale : const Locale('en'),
    );
  }

  @override
  bool shouldReload(covariant AppWidgetsLocalizationsDelegate oldDelegate) =>
      false;
}
