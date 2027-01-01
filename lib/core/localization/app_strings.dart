import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppStrings {
  const AppStrings(this.locale);
  final Locale locale;

  static const supportedLocales = [Locale('ar'), Locale('en')];
  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings)!;

  bool get isArabic => locale.languageCode == 'ar';
  String get appName => isArabic ? 'دفتر متجري' : 'Daftar Matjari';
  String get welcome =>
      isArabic ? 'مرحباً بك في دفتر متجري' : 'Welcome to Daftar Matjari';
  String get phaseOne => isArabic
      ? 'تم إعداد الهيكل الأساسي للتطبيق. ستضاف وحدات الحسابات والمخزون والعملات في المراحل التالية.'
      : 'The application foundation is ready. Accounting, inventory, and currency modules will follow.';
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) => AppStrings.supportedLocales
      .any((supported) => supported.languageCode == locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture<AppStrings>(AppStrings(locale));

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppStrings> old) => false;
}
