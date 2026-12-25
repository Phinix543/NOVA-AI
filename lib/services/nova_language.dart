import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide language preference shared by Android and Windows builds.
final ValueNotifier<Locale> novaLocale = ValueNotifier(const Locale('id'));

Future<void> loadAurevaLanguage() async {
  final preferences = await SharedPreferences.getInstance();
  final code = preferences.getString('nova_language') ?? 'id';
  novaLocale.value = Locale(code == 'en' ? 'en' : 'id');
}

Future<void> setAurevaLanguage(String languageCode) async {
  final code = languageCode == 'en' ? 'en' : 'id';
  novaLocale.value = Locale(code);
  final preferences = await SharedPreferences.getInstance();
  await preferences.setString('nova_language', code);
}

String novaText(BuildContext context, String indonesia, String english) {
  return Localizations.localeOf(context).languageCode == 'en'
      ? english
      : indonesia;
}
